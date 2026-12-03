"
I am the backend that runs mutool, through a GtPdfiMutoolRunner, with a JavaScript extractor script assembled from my class-side methods. The script writes a dump of the objects and page events and, when my raster scale is positive, PNG rasters at that scale. I probe the mutool version when I am created and answer a GtPdfiNoDump when the executable does not exist.
"
Class {
	#name : 'GtPdfiMutoolBackend',
	#superclass : 'GtPdfiBackend',
	#instVars : [
		'executable',
		'rasterScale',
		'version'
	],
	#category : 'GtPdfi-Mutool',
	#package : 'GtPdfi-Mutool'
}

{ #category : 'instance creation' }
GtPdfiMutoolBackend class >> default [
	^self rasterScale: 2
]

{ #category : 'instance creation' }
GtPdfiMutoolBackend class >> executable: anExecutable rasterScale: aNumber [
	^self new setExecutable: anExecutable rasterScale: aNumber
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorAppearance [
	^'function appearanceObjectNum(annotationObject) {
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
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorArguments [
	^'var pdfPath = scriptArgs[0], outDir = scriptArgs[1], scale = parseFloat(scriptArgs[2]), what = scriptArgs[3] || "all", backendVersion = scriptArgs[4] || "unknown";'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorBoxes [
	^'function bboxOf(points) {
	if (!points.length) return null;
	var b = [Infinity, Infinity, -Infinity, -Infinity];
	points.forEach(function (p) { b[0] = Math.min(b[0], p[0]); b[1] = Math.min(b[1], p[1]); b[2] = Math.max(b[2], p[0]); b[3] = Math.max(b[3], p[1]); });
	return b;
}
function unitSquareBox(ctm) { return bboxOf([transformPoint(ctm, 0, 0), transformPoint(ctm, 1, 0), transformPoint(ctm, 0, 1), transformPoint(ctm, 1, 1)]); }
function colorArray(color) { return Array.prototype.slice.call(color || []); }
function matrixArray(m) { return Array.prototype.slice.call(m); }'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorClipPathEvents [
	^'		clipPath: function (path, evenOdd, ctm) { var d = pathData(path, ctm); events.push({ kind: "clipPath", evenOdd: !!evenOdd, path: d.path, bbox: d.bbox }); },
		clipStrokePath: function (path, stroke, ctm) { var d = pathData(path, ctm); events.push({ kind: "clipStrokePath", path: d.path, bbox: d.bbox, lineWidth: lineWidthOf(stroke) }); }
	};
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorCompatibility [
	"§4.3 item 15: mutool 1.25 and mutool 1.26 or later answer the stroke state, the colour space name and the PDF version differently; mutool 1.25 passes no colour space for a Lab colour"
	^'function lineWidthOf(stroke) {
	return typeof stroke.getLineWidth === "function" ? stroke.getLineWidth() : stroke.lineWidth;
}
function colorSpaceName(cs) {
	return cs && typeof cs.getName === "function" ? cs.getName() : String(cs);
}
function pdfVersionOf(doc) {
	var version = doc.getVersion();
	if (typeof version === "number") return Math.floor(version / 10) + "." + (version % 10);
	return version ? version.major + "." + version.minor : null;
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorDictValue [
	^'function dictValue(obj) {
	var entries = [];
	obj.forEach(function (each, name) { entries.push({ key: name, value: value(each) }); });
	return { kind: "dict", entries: entries };
}
function writeJson(name, jsonObject) {
	var buffer = new Buffer();
	buffer.write(JSON.stringify(jsonObject));
	buffer.save(outDir + "/" + name);
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorEventRecorder [
	^'function eventRecorder(events) {
	var device = {};
	[pathEvents(events), textEvents(events), imageEvents(events), markerEvents(events)].forEach(function (part) {
		Object.keys(part).forEach(function (name) { device[name] = part[name]; });
	});
	return device;
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorGeometry [
	^'function transformPoint(m, x, y) { return [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]]; }
function concat(a, b) {
	return [a[0] * b[0] + a[1] * b[2], a[0] * b[1] + a[1] * b[3], a[2] * b[0] + a[3] * b[2], a[2] * b[1] + a[3] * b[3],
		a[4] * b[0] + a[5] * b[2] + b[4], a[4] * b[1] + a[5] * b[3] + b[5]];
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorGlyphs [
	^'function glyphs(text, ctm) {
	var result = [];
	text.walk({ showGlyph: function (font, trm, gid, unicode) {
		var m = concat(trm, ctm);
		result.push({ gid: gid, unicode: unicode, font: font.getName(), origin: [m[4], m[5]], size: Math.sqrt(m[2] * m[2] + m[3] * m[3]), trm: m, advance: gid < 0 ? 0 : font.advanceGlyph(gid, 0) });
	} });
	return result;
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorHex [
	^'function hex(bytes) {
	var digits = "0123456789abcdef", chunks = [], part = [];
	for (var i = 0; i < bytes.length; i++) {
		part.push(digits[(bytes[i] >> 4) & 15] + digits[bytes[i] & 15]);
		if (part.length === 512) { chunks.push(part.join("")); part = []; }
	}
	chunks.push(part.join(""));
	return chunks.join("");
}
function isAbsent(obj) { return obj === null || obj === undefined || obj.isNull(); }
function key(name) { return JSON.stringify(name) + ":"; }'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorImageEvents [
	^'function imageEvents(events) {
	function placed(kind, image, ctm) { return { kind: kind, ctm: matrixArray(ctm), bbox: unitSquareBox(ctm), width: image.getWidth(), height: image.getHeight() }; }
	return {
		fillImage: function (image, ctm, alpha) { var e = placed("image", image, ctm); e.alpha = alpha; events.push(e); },
		fillImageMask: function (image, ctm, cs, color, alpha) { var e = placed("imageMask", image, ctm); e.colorSpace = colorSpaceName(cs); e.color = colorArray(color); e.alpha = alpha; events.push(e); },
		clipImageMask: function (image, ctm) { events.push(placed("clipImageMask", image, ctm)); },
		fillShade: function (shade, ctm, alpha) { events.push({ kind: "shading", ctm: matrixArray(ctm), alpha: alpha }); }
	};
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorMain [
	^'var doc = Document.openDocument(pdfPath), pageCount = doc.countPages();
if (what === "all" || what === "document") writeManifest(doc, writeObjects(doc), pageCount);
if (what === "all") for (var p = 1; p <= pageCount; p++) writePage(doc, p);
if (what.indexOf("page:") === 0) writePage(doc, parseInt(what.slice(5)));'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorManifest [
	^'function pageList(pageCount) {
	var pages = [];
	for (var n = 1; n <= pageCount; n++) pages.push({ number: n, file: "pages/" + ("000" + n).slice(-4) + ".json" });
	return pages;
}
function fileNameOf(path) { return path.split("/").pop().split(String.fromCharCode(92)).pop(); }
function writeManifest(doc, count, pageCount) {
	writeJson("manifest.json", {
		schema: "gtpdfi-dump", version: 1,
		backend: { name: "mutool", version: backendVersion },
		source: { fileName: fileNameOf(pdfPath), byteSize: readFile(pdfPath).length },
		document: { pdfVersion: pdfVersionOf(doc), pageCount: pageCount, repaired: doc.wasRepaired(), needsPassword: doc.needsPassword() },
		trailer: dictValue(doc.getTrailer()),
		objects: { file: "objects.json", count: count },
		pages: pageList(pageCount)
	});
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorMarkerEvents [
	^'function markerEvents(events) {
	function marker(name, label) { events.push({ kind: "marker", marker: name, label: label === undefined || label === null ? null : String(label) }); }
	return {
		popClip: function () { marker("popClip"); },
		beginMask: function () { marker("beginMask"); }, endMask: function () { marker("endMask"); },
		beginGroup: function () { marker("beginGroup"); }, endGroup: function () { marker("endGroup"); },
		beginTile: function () { marker("beginTile"); }, endTile: function () { marker("endTile"); },'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorObjects [
	^'function objectEntry(doc, num) {
	var indirect = doc.newIndirect(num, 0), resolved = indirect.resolve();
	if (isAbsent(resolved)) return { kind: "missing", num: num };
	if (indirect.isStream()) return { kind: "stream", num: num, value: dictValue(resolved), stream: streamData(indirect, num) };
	return { kind: "object", num: num, value: value(resolved) };
}
function writeObjects(doc) {
	var buffer = new Buffer(), count = doc.countObjects();
	buffer.write("{" + key("objects") + "[");
	for (var num = 1; num < count; num++) buffer.write((num > 1 ? "," : "") + JSON.stringify(objectEntry(doc, num)));
	buffer.write("]}");
	buffer.save(outDir + "/objects.json");
	return count;
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorOperatorMap [
	"No dquote callback: MuPDF 1.25 fails with 'TypeError: number is not callable' on every page with a double-quote operator when it is registered, so the backend never reports that operator (INSTRUCTIONS §4.3)"
	^'var operatorMap = {
	fstar: "f*", Bstar: "B*", bstar: "b*", Wstar: "W*", Tstar: "T*", squote: String.fromCharCode(39),
	SC_color: "SCN", SC_pattern: "SCN", SC_shade: "SCN", sc_color: "scn", sc_pattern: "scn", sc_shade: "scn",
	Do_image: "Do"
};'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorOperatorRecorder [
	^'var plainOperators = ("w J j M d ri i q Q cm m l c v y h re S s f F B b n W BT ET Tc Tw Tz TL Tf Tr Ts Td TD Tm Tj TJ d0 d1 " +
	"CS cs G g RG rg K k sh MP DP BMC BDC EMC BX EX").split(" ");
function operatorRecorder(names) {
	var processor = {};
	plainOperators.forEach(function (n) { processor["op_" + n] = function () { names.push(n); }; });
	Object.keys(operatorMap).forEach(function (n) { processor["op_" + n] = function () { names.push(operatorMap[n]); }; });
	return processor;
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorPathData [
	^'function pathData(path, ctm) {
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
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorPathEvents [
	^'function pathEvents(events) {
	return {
		fillPath: function (path, evenOdd, ctm, cs, color, alpha) { var d = pathData(path, ctm); events.push({ kind: "fillPath", evenOdd: !!evenOdd, path: d.path, bbox: d.bbox, colorSpace: colorSpaceName(cs), color: colorArray(color), alpha: alpha }); },
		strokePath: function (path, stroke, ctm, cs, color, alpha) { var d = pathData(path, ctm); events.push({ kind: "strokePath", path: d.path, bbox: d.bbox, lineWidth: lineWidthOf(stroke), colorSpace: colorSpaceName(cs), color: colorArray(color), alpha: alpha }); },'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorRaster [
	^'function rasterOf(page, file) {
	if (!(scale > 0)) return null;
	var pixmap = page.toPixmap(Matrix.scale(scale, scale), ColorSpace.DeviceRGB, false, true);
	pixmap.saveAsPNG(outDir + "/" + file + ".png");
	return { file: file + ".png", scale: scale, width: pixmap.getWidth(), height: pixmap.getHeight() };
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorScript [
	"§4.3: the script is kept in short methods"
	^(String with: Character lf) join: 
			{self extractorArguments.
			self extractorHex.
			self extractorCompatibility.
			self extractorValue.
			self extractorDictValue.
			self extractorStreamData.
			self extractorObjects.
			self extractorOperatorMap.
			self extractorOperatorRecorder.
			self extractorGeometry.
			self extractorBoxes.
			self extractorPathData.
			self extractorGlyphs.
			self extractorPathEvents.
			self extractorClipPathEvents.
			self extractorTextEvents.
			self extractorImageEvents.
			self extractorMarkerEvents.
			self extractorStructureEvents.
			self extractorEventRecorder.
			self extractorAppearance.
			self extractorSources.
			self extractorWriteSource.
			self extractorRaster.
			self extractorWritePage.
			self extractorManifest.
			self extractorMain}
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorSources [
	^'function pageSource(page) {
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
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorStreamData [
	^'function streamData(indirect, num) {
	var raw = indirect.readRawStream(), rawFile = "streams/" + num + ".raw";
	raw.save(outDir + "/" + rawFile);
	var stream = { rawFile: rawFile, rawLength: raw.length, decodedFile: null, decodedLength: null, decodeError: null };
	try {
		var decoded = indirect.readStream();
		stream.decodedFile = "streams/" + num + ".decoded";
		stream.decodedLength = decoded.length;
		decoded.save(outDir + "/" + stream.decodedFile);
	} catch (error) { stream.decodeError = String(error); }
	return stream;
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorStructureEvents [
	^'		beginLayer: function (name) { marker("beginLayer", name); }, endLayer: function () { marker("endLayer"); },
		beginStructure: function (standard, raw) { marker("beginStructure", raw); }, endStructure: function () { marker("endStructure"); },
		beginMetatext: function (type, text) { marker("beginMetatext", text); }, endMetatext: function () { marker("endMetatext"); }
	};
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorTextEvents [
	^'function textEvents(events) {
	function text(mode, t, ctm, cs, color, alpha) { events.push({ kind: "text", mode: mode, glyphs: glyphs(t, ctm), colorSpace: cs === null ? null : colorSpaceName(cs), color: color === null ? null : colorArray(color), alpha: alpha }); }
	return {
		fillText: function (t, ctm, cs, color, alpha) { text("fill", t, ctm, cs, color, alpha); },
		strokeText: function (t, stroke, ctm, cs, color, alpha) { text("stroke", t, ctm, cs, color, alpha); },
		clipText: function (t, ctm) { text("clip", t, ctm, null, null, null); },
		clipStrokeText: function (t, stroke, ctm) { text("clipStroke", t, ctm, null, null, null); },
		ignoreText: function (t, ctm) { text("invisible", t, ctm, null, null, null); }
	};
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorValue [
	^'function value(obj) {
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
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorWritePage [
	^'function writePage(doc, number) {
	var page = doc.loadPage(number - 1), file = "pages/" + ("000" + number).slice(-4), sources = [], buffer = new Buffer();
	sources.push(pageSource(page));
	page.getAnnotations().forEach(function (annotation) { sources.push(annotationSource("annotation", annotation, page)); });
	page.getWidgets().forEach(function (widget) { sources.push(annotationSource("widget", widget, page)); });
	var raster = rasterOf(page, file);
	buffer.write("{" + key("number") + number + "," + key("objectNum") + page.getObject().asIndirect() + "," + key("bounds") + JSON.stringify(matrixArray(page.getBounds()))
		+ "," + key("userToDevice") + JSON.stringify(matrixArray(page.getTransform())) + "," + key("raster") + JSON.stringify(raster) + "," + key("sources") + "[");
	sources.forEach(function (source, index) { writeSource(buffer, source, index === 0); });
	buffer.write("]}");
	buffer.save(outDir + "/" + file + ".json");
}'
]

{ #category : 'extractor' }
GtPdfiMutoolBackend class >> extractorWriteSource [
	^'function writeSource(buffer, source, first) {
	buffer.write((first ? "" : ",") + "{" + key("kind") + JSON.stringify(source.kind) + "," + key("objectNum") + source.objectNum + "," + key("annotsIndex") + JSON.stringify(source.annotsIndex) + "," + key("annotationType") + JSON.stringify(source.annotationType)
		+ "," + key("appearanceObjectNum") + JSON.stringify(source.appearanceObjectNum) + "," + key("operatorNames") + JSON.stringify(source.operatorNames) + "," + key("events") + "[");
	source.events.forEach(function (event, index) { buffer.write((index ? "," : "") + JSON.stringify(event)); });
	buffer.write("]}");
}'
]

{ #category : 'instance creation' }
GtPdfiMutoolBackend class >> rasterScale: aNumber [
	^self executable: GtPdfiMutoolLocation executable rasterScale: aNumber
]

{ #category : 'accessing' }
GtPdfiMutoolBackend >> description [
	^'mutool ' , version , ' (raster scale ' , rasterScale printString , ')'
]

{ #category : 'dumping' }
GtPdfiMutoolBackend >> dumpOf: aGtPdfiFile [
	self isAvailable
		ifFalse: 
			[^GtPdfiNoDump
				failure: 'the mutool executable does not exist: ' , executable asString].
	^(GtPdfiMutoolRunner backend: self file: aGtPdfiFile) run
]

{ #category : 'accessing' }
GtPdfiMutoolBackend >> executable [
	^executable
]

{ #category : 'running' }
GtPdfiMutoolBackend >> exitStatusOf: anOutput [
	"A process ended by a signal has no exit code"
	^anOutput status hasCode ifTrue: [anOutput status code] ifFalse: [-1]
]

{ #category : 'accessing' }
GtPdfiMutoolBackend >> extractorScript [
	^self class extractorScript
]

{ #category : 'testing' }
GtPdfiMutoolBackend >> isAvailable [
	^executable exists
]

{ #category : 'running' }
GtPdfiMutoolBackend >> linesOf: aString [
	"§4.4: split at CRLF, LF or CR and drop empty lines"
	^aString lines reject: [:each | each isEmpty]
]

{ #category : 'running' }
GtPdfiMutoolBackend >> probeVersion [
	"§4.3.12: mutool prints 'mutool version X.Y.Z' when it is run without arguments"
	| output lines |
	self isAvailable ifFalse: [^'unknown'].
	output := self run: #().
	lines := (self linesOf: output stdout) , (self linesOf: output stderr).
	^(lines detect: [:each | each beginsWith: 'mutool version ']
		ifNone: ['mutool version unknown']) allButFirst: 'mutool version ' size
]

{ #category : 'accessing' }
GtPdfiMutoolBackend >> rasterScale [
	^rasterScale
]

{ #category : 'running' }
GtPdfiMutoolBackend >> run: someArguments [
	"GT's external process API; only run when isAvailable, since a missing executable answers an empty output instead of an error"
	^(GtExternalProcessBuilder new)
		command: executable fullName;
		args: someArguments;
		pipeStdout;
		pipeStderr;
		output
]

{ #category : 'initialization' }
GtPdfiMutoolBackend >> setExecutable: anExecutable rasterScale: aNumber [
	executable := anExecutable.
	rasterScale := aNumber.
	version := self probeVersion
]

{ #category : 'accessing' }
GtPdfiMutoolBackend >> version [
	^version
]
