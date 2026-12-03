// Proof-of-concept extractor for gtpdfi-dump v1 (not normative; proves the schema is extractable with mutool 1.25).
// Usage: mutool run dump-poc.js <pdf> <outDir> <scale> <what> <backendVersion>
//   scale: raster scale (0 = no raster); what: all | document | page:<n>
// The caller must create <outDir>, <outDir>/streams and <outDir>/pages beforehand (mujs cannot create directories).

var pdfPath = scriptArgs[0], outDir = scriptArgs[1], scale = parseFloat(scriptArgs[2]), what = scriptArgs[3] || "all", backendVersion = scriptArgs[4] || "unknown";

function hex(bytes) {
	var digits = "0123456789abcdef", chunks = [], part = [];
	for (var i = 0; i < bytes.length; i++) {
		part.push(digits[(bytes[i] >> 4) & 15] + digits[bytes[i] & 15]);
		if (part.length === 512) { chunks.push(part.join("")); part = []; }
	}
	chunks.push(part.join(""));
	return chunks.join("");
}

function isAbsent(obj) { return obj === null || obj === undefined || obj.isNull(); }

function value(obj) {
	if (obj === null || obj === undefined) return { kind: "null" };
	if (obj.isIndirect()) return { kind: "ref", num: obj.asIndirect() };
	if (obj.isNull()) return { kind: "null" };
	if (obj.isBoolean()) return { kind: "bool", value: obj.asBoolean() };
	if (obj.isInteger()) return { kind: "int", value: obj.asNumber() };
	if (obj.isNumber()) return { kind: "real", value: obj.asNumber() };
	if (obj.isName()) return { kind: "name", value: obj.asName() };
	if (obj.isString()) return { kind: "string", hex: hex(obj.asByteString()) };
	if (obj.isArray()) { var items = []; obj.forEach(function (each) { items.push(value(each)); }); return { kind: "array", items: items }; }
	if (obj.isDictionary()) return dictValue(obj);
	return { kind: "null" };
}

function dictValue(obj) {
	var entries = [];
	obj.forEach(function (each, key) { entries.push({ key: key, value: value(each) }); });
	return { kind: "dict", entries: entries };
}

function writeJson(name, jsonObject) {
	var buffer = new Buffer();
	buffer.write(JSON.stringify(jsonObject));
	buffer.save(outDir + "/" + name);
}

function writeObjects(doc) {
	var buffer = new Buffer(), count = doc.countObjects();
	buffer.write("{\"objects\":[");
	for (var num = 1; num < count; num++) {
		var indirect = doc.newIndirect(num, 0), resolved = indirect.resolve(), entry;
		if (isAbsent(resolved)) entry = { kind: "missing", num: num };
		else if (indirect.isStream()) {
			var raw = indirect.readRawStream(), rawFile = "streams/" + num + ".raw";
			raw.save(outDir + "/" + rawFile);
			var stream = { rawFile: rawFile, rawLength: raw.length, decodedFile: null, decodedLength: null, decodeError: null };
			try {
				var decoded = indirect.readStream();
				stream.decodedFile = "streams/" + num + ".decoded";
				stream.decodedLength = decoded.length;
				decoded.save(outDir + "/" + stream.decodedFile);
			} catch (error) { stream.decodeError = String(error); }
			entry = { kind: "stream", num: num, value: dictValue(resolved), stream: stream };
		} else entry = { kind: "object", num: num, value: value(resolved) };
		buffer.write((num > 1 ? "," : "") + JSON.stringify(entry));
	}
	buffer.write("]}");
	buffer.save(outDir + "/objects.json");
	return count;
}

// No dquote: installing op_dquote makes mutool 1.25 throw "TypeError: number is not callable", so `"` is never reported.
var operatorMap = {
	fstar: "f*", Bstar: "B*", bstar: "b*", Wstar: "W*", Tstar: "T*", squote: "'",
	SC_color: "SCN", SC_pattern: "SCN", SC_shade: "SCN", sc_color: "scn", sc_pattern: "scn", sc_shade: "scn",
	Do_image: "Do"
};
var plainOperators = ("w J j M d ri i q Q cm m l c v y h re S s f F B b n W BT ET Tc Tw Tz TL Tf Tr Ts Td TD Tm Tj TJ d0 d1 " +
	"CS cs G g RG rg K k sh MP DP BMC BDC EMC BX EX").split(" ");

function operatorRecorder(names) {
	var processor = {};
	plainOperators.forEach(function (n) { processor["op_" + n] = function () { names.push(n); }; });
	Object.keys(operatorMap).forEach(function (n) { processor["op_" + n] = function () { names.push(operatorMap[n]); }; });
	return processor;
}

function transformPoint(m, x, y) { return [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]]; }
function concat(a, b) {
	return [a[0] * b[0] + a[1] * b[2], a[0] * b[1] + a[1] * b[3], a[2] * b[0] + a[3] * b[2], a[2] * b[1] + a[3] * b[3],
		a[4] * b[0] + a[5] * b[2] + b[4], a[4] * b[1] + a[5] * b[3] + b[5]];
}
function bboxOf(points) {
	if (!points.length) return null;
	var b = [Infinity, Infinity, -Infinity, -Infinity];
	points.forEach(function (p) { b[0] = Math.min(b[0], p[0]); b[1] = Math.min(b[1], p[1]); b[2] = Math.max(b[2], p[0]); b[3] = Math.max(b[3], p[1]); });
	return b;
}
function pathData(path, ctm) {
	var segments = [], points = [];
	function seg(op, coords) {
		var transformed = [];
		for (var i = 0; i < coords.length; i += 2) { var p = transformPoint(ctm, coords[i], coords[i + 1]); points.push(p); transformed.push(p[0], p[1]); }
		segments.push({ op: op, points: transformed });
	}
	path.walk({
		moveTo: function (x, y) { seg("moveTo", [x, y]); },
		lineTo: function (x, y) { seg("lineTo", [x, y]); },
		curveTo: function (a, b, c, d, e, f) { seg("curveTo", [a, b, c, d, e, f]); },
		closePath: function () { seg("closePath", []); }
	});
	return { path: segments, bbox: bboxOf(points) };
}
function unitSquareBox(ctm) { return bboxOf([transformPoint(ctm, 0, 0), transformPoint(ctm, 1, 0), transformPoint(ctm, 0, 1), transformPoint(ctm, 1, 1)]); }
function colorArray(color) { return Array.prototype.slice.call(color || []); }
function glyphs(text, ctm) {
	var result = [];
	text.walk({ showGlyph: function (font, trm, gid, unicode) {
		var m = concat(trm, ctm);
		result.push({ gid: gid, unicode: unicode, font: font.getName(), origin: [m[4], m[5]], size: Math.sqrt(m[2] * m[2] + m[3] * m[3]), trm: m, advance: gid < 0 ? 0 : font.advanceGlyph(gid, 0) });
	} });
	return result;
}

// mutool 1.25 and mutool 1.26 or later answer the stroke state, the colour space name and the PDF version differently.
function lineWidthOf(stroke) {
	return typeof stroke.getLineWidth === "function" ? stroke.getLineWidth() : stroke.lineWidth;
}
function colorSpaceName(cs) {
	return cs && typeof cs.getName === "function" ? cs.getName() : String(cs);
}
function pdfVersionOf(doc) {
	var version = doc.getVersion();
	if (typeof version === "number") return Math.floor(version / 10) + "." + (version % 10);
	return version ? version.major + "." + version.minor : null;
}

function eventRecorder(events) {
	function marker(name, label) { events.push({ kind: "marker", marker: name, label: label === undefined || label === null ? null : String(label) }); }
	return {
		fillPath: function (path, evenOdd, ctm, cs, color, alpha) { var d = pathData(path, ctm); events.push({ kind: "fillPath", evenOdd: !!evenOdd, path: d.path, bbox: d.bbox, colorSpace: colorSpaceName(cs), color: colorArray(color), alpha: alpha }); },
		strokePath: function (path, stroke, ctm, cs, color, alpha) { var d = pathData(path, ctm); events.push({ kind: "strokePath", path: d.path, bbox: d.bbox, lineWidth: lineWidthOf(stroke), colorSpace: colorSpaceName(cs), color: colorArray(color), alpha: alpha }); },
		clipPath: function (path, evenOdd, ctm) { var d = pathData(path, ctm); events.push({ kind: "clipPath", evenOdd: !!evenOdd, path: d.path, bbox: d.bbox }); },
		clipStrokePath: function (path, stroke, ctm) { var d = pathData(path, ctm); events.push({ kind: "clipStrokePath", path: d.path, bbox: d.bbox, lineWidth: lineWidthOf(stroke) }); },
		fillText: function (text, ctm, cs, color, alpha) { events.push({ kind: "text", mode: "fill", glyphs: glyphs(text, ctm), colorSpace: colorSpaceName(cs), color: colorArray(color), alpha: alpha }); },
		strokeText: function (text, stroke, ctm, cs, color, alpha) { events.push({ kind: "text", mode: "stroke", glyphs: glyphs(text, ctm), colorSpace: colorSpaceName(cs), color: colorArray(color), alpha: alpha }); },
		clipText: function (text, ctm) { events.push({ kind: "text", mode: "clip", glyphs: glyphs(text, ctm), colorSpace: null, color: null, alpha: null }); },
		clipStrokeText: function (text, stroke, ctm) { events.push({ kind: "text", mode: "clipStroke", glyphs: glyphs(text, ctm), colorSpace: null, color: null, alpha: null }); },
		ignoreText: function (text, ctm) { events.push({ kind: "text", mode: "invisible", glyphs: glyphs(text, ctm), colorSpace: null, color: null, alpha: null }); },
		fillImage: function (image, ctm, alpha) { events.push({ kind: "image", ctm: Array.prototype.slice.call(ctm), bbox: unitSquareBox(ctm), width: image.getWidth(), height: image.getHeight(), alpha: alpha }); },
		fillImageMask: function (image, ctm, cs, color, alpha) { events.push({ kind: "imageMask", ctm: Array.prototype.slice.call(ctm), bbox: unitSquareBox(ctm), width: image.getWidth(), height: image.getHeight(), colorSpace: colorSpaceName(cs), color: colorArray(color), alpha: alpha }); },
		clipImageMask: function (image, ctm) { events.push({ kind: "clipImageMask", ctm: Array.prototype.slice.call(ctm), bbox: unitSquareBox(ctm), width: image.getWidth(), height: image.getHeight() }); },
		fillShade: function (shade, ctm, alpha) { events.push({ kind: "shading", ctm: Array.prototype.slice.call(ctm), alpha: alpha }); },
		popClip: function () { marker("popClip"); },
		beginMask: function () { marker("beginMask"); }, endMask: function () { marker("endMask"); },
		beginGroup: function () { marker("beginGroup"); }, endGroup: function () { marker("endGroup"); },
		beginTile: function () { marker("beginTile"); }, endTile: function () { marker("endTile"); },
		beginLayer: function (name) { marker("beginLayer", name); }, endLayer: function () { marker("endLayer"); },
		beginStructure: function (standard, raw) { marker("beginStructure", raw); }, endStructure: function () { marker("endStructure"); },
		beginMetatext: function (type, text) { marker("beginMetatext", text); }, endMetatext: function () { marker("endMetatext"); }
	};
}

function appearanceObjectNum(annotationObject) {
	var normal = annotationObject.get("AP");
	if (isAbsent(normal)) return null;
	normal = normal.get("N");
	if (isAbsent(normal)) return null;
	if (normal.isIndirect() && normal.isStream()) return normal.asIndirect();
	if (normal.isDictionary()) {
		var state = annotationObject.get("AS");
		if (!isAbsent(state) && state.isName()) {
			var selected = normal.get(state.asName());
			if (!isAbsent(selected) && selected.isIndirect() && selected.isStream()) return selected.asIndirect();
		}
	}
	return null;
}

function pageSource(page) {
	var names = [], events = [];
	page.process(operatorRecorder(names));
	page.runPageContents(eventRecorder(events), Matrix.identity);
	return { kind: "pageContents", objectNum: page.getObject().asIndirect(), annotsIndex: null, annotationType: null, appearanceObjectNum: null, operatorNames: names, events: events };
}

function annotsIndex(page, object) {
	var annots = page.getObject().get("Annots");
	if (isAbsent(annots) || !annots.isArray()) return null;
	for (var k = 0; k < annots.length; k++) {
		var entry = annots.get(k);
		if (object.isIndirect() ? entry.isIndirect() && entry.asIndirect() === object.asIndirect() : !entry.isIndirect() && !entry.compare(object)) return k;
	}
	return null;
}

function annotationSource(kind, annotation, page) {
	var events = [], object = annotation.getObject();
	annotation.run(eventRecorder(events), Matrix.identity);
	return { kind: kind, objectNum: object.isIndirect() ? object.asIndirect() : 0, annotsIndex: annotsIndex(page, object), annotationType: annotation.getType(), appearanceObjectNum: appearanceObjectNum(object), operatorNames: [], events: events };
}

function writePage(doc, number) {
	var page = doc.loadPage(number - 1), sources = [], file = "pages/" + ("000" + number).slice(-4);
	sources.push(pageSource(page));
	page.getAnnotations().forEach(function (annotation) { sources.push(annotationSource("annotation", annotation, page)); });
	page.getWidgets().forEach(function (widget) { sources.push(annotationSource("widget", widget, page)); });
	var raster = null;
	if (scale > 0) {
		var pixmap = page.toPixmap(Matrix.scale(scale, scale), ColorSpace.DeviceRGB, false, true);
		pixmap.saveAsPNG(outDir + "/" + file + ".png");
		raster = { file: file + ".png", scale: scale, width: pixmap.getWidth(), height: pixmap.getHeight() };
	}
	writeJson(file + ".json", {
		number: number, objectNum: page.getObject().asIndirect(), bounds: Array.prototype.slice.call(page.getBounds()),
		userToDevice: Array.prototype.slice.call(page.getTransform()), raster: raster, sources: sources
	});
}

var doc = Document.openDocument(pdfPath);
var pageCount = doc.countPages();
if (what === "all" || what === "document") {
	var count = writeObjects(doc), pages = [];
	for (var n = 1; n <= pageCount; n++) pages.push({ number: n, file: "pages/" + ("000" + n).slice(-4) + ".json" });
	writeJson("manifest.json", {
		schema: "gtpdfi-dump", version: 1,
		backend: { name: "mutool", version: backendVersion },
		source: { fileName: pdfPath.replace(/^.*[\\\/]/, ""), byteSize: readFile(pdfPath).length },
		document: { pdfVersion: pdfVersionOf(doc), pageCount: pageCount, repaired: doc.wasRepaired(), needsPassword: doc.needsPassword() },
		trailer: dictValue(doc.getTrailer()),
		objects: { file: "objects.json", count: count },
		pages: pages
	});
}
if (what === "all") for (var p = 1; p <= pageCount; p++) writePage(doc, p);
if (what.indexOf("page:") === 0) writePage(doc, parseInt(what.slice(5)));
