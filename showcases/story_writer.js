// Lays out an HTML file with MuPDF's Story and writes it as PDF with MuPDF's DocumentWriter.
// The place/draw loop follows the Story example of the MuPDF documentation.
// Usage: mutool run story_writer.js <html file> <output pdf> <width> <height> <margin> <fonts folder>
// The fonts folder holds the Source Sans Pro subsets; the CSS makes Story use them instead of MuPDF's built-in fonts.
var html = read(scriptArgs[0]);
var width = parseFloat(scriptArgs[2]), height = parseFloat(scriptArgs[3]), margin = parseFloat(scriptArgs[4]);
var css = "@font-face { font-family: Sans; src: url(SourceSansPro-Regular.showcase.ttf); }" +
	"@font-face { font-family: Sans; font-weight: bold; src: url(SourceSansPro-Bold.showcase.ttf); }" +
	"body { font-family: Sans; font-size: 10pt; } h1 { font-size: 15pt; } p { margin: 0 0 6pt 0; text-align: justify; }";
var writer = new DocumentWriter(scriptArgs[1], "pdf", "compress");
var story = new Story(html, css, 10, new Archive(scriptArgs[5]));
var more = true;
while (more) {
	var device = writer.beginPage([0, 0, width, height]);
	var placed = story.place([margin, margin, width - margin, height - margin]);
	story.draw(device, Matrix.identity);
	writer.endPage();
	more = placed.more;
}
writer.close();
