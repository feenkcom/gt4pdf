# Sparta selectors seen while Bloc drew Lepiter figures

What Bloc sent to a Sparta canvas while 106 element and example snippets of the Glamorous Toolkit Book were drawn headless in plain GT
1.1.725. A starting point for `GtPdfwSpartaCanvas` (WRITER.md §W11.8), not a contract: re-probe in the image you work in (milestone W8.1).

## How Bloc reaches the canvas
- Exporters do `anElement forceLayout`, compute the bounds, create the canvas, then `aCanvas transform by: [ … scaleBy: / translateBy: … ]
  during: [ anElement fullDrawOnSpartaCanvas: aCanvas ]`. Any object answering the Sparta canvas protocol can be passed to
  `fullDrawOnSpartaCanvas:`.
- `SpartaCanvas` (Sparta-Core) is abstract. Its builder factories are `fill`, `stroke`, `text`, `clip`, `transform`, `layer`, `paint`,
  `shape`, `path`, `figure`, `bitmap`, `font`, `filter`, `mask`, `shadow`, each answering a painter or builder obtained from
  `fillPainter`, `strokePainter`, `textPainter`, … (subclass responsibilities).
- Painters use double dispatch on path and paint: `SpartaFillPainter>>draw` → `aPath spartaFillOn:with:` → `fillRectangle:` →
  `Color>>spartaFillRectangle:with:` → backend `fillRectangle:withSolidColor:`.
- Abstract classes in Sparta-Core: `SpartaFillPainter`, `SpartaStrokePainter`, `SpartaTextPainter`, `SpartaClipper`,
  `SpartaTransformationBuilder`, `SpartaLayerBuilder`, `SpartaShapeFactory`, `SpartaPaintProvider`, `SpartaFontBuilder`,
  `SpartaBitmapBuilder`, trait `TSpartaPathBuilder`. `SpartaFigurePainter` (backgrounds and borders) is generic and delegates to fill and
  stroke.
- `SpartaCanvas>>identity` answers the canvas class; `BlPathCache` rebuilds paths when it changes, so a new canvas class gets its own paths.
- Outside Sparta's Skia classes, two methods on the export path use the native `surfaceCanvas`: `SkiaParagraph>>paintOn:at:` (called by
  `BrTextEditorParagraphElement>>drawChildrenOnSpartaCanvas:`, i.e. every editor) and `BlSkiaSvgElement>>drawOnSpartaCanvas:`.

## Entry points from Bloc and Brick (call counts in the sample)
canvas `transform` (14,493), `layer` + `alpha:` + `when:during:` (12,081; never translucent in the sample), `clip` + `when:by:during:` /
`by:during:` (8,726), `paint` + `color:` (8,260), `figure` (3,097), `text` (2,418), `stroke` (854), `fill` (218), `shape` (1,662), `path` /
`path:` (about 1,000), `identity`, `compose:during:` (786, `#composeSource`), `drawTextParagraph:`.

Figure painter: `path: background: backgroundAlpha: border: borderAlpha: width: miterLimit: dashPattern: dashOffset: joinMiter capButt
capRound capSquare borderInside borderCentered draw`.

Path builder: `absolute relative moveTo: lineTo: curveVia:to: curveVia:and:to: arcTo:angle:cw: arcAround:radius:startAngle:endAngle:
close currentPoint finish build fillType:`; shapes `roundedRectangle:radii: circleAt:radius: ellipse: line:to:`; rectangles are passed
as `Rectangle` or `BlBounds` directly.

## Backend operations reached (what a recording canvas must implement)
- transformation: `push:` / `pop:` (11,117);
- clipper: `pushRectangle:` 7,569, `pushRoundedRectangle:` 854, `pushPath:` 743, `pushCircle:` 126, `pop`;
- fill: `fillRectangle:withSolidColor:` 1,442, `fillPath:withSolidColor:` 956, `fillRoundedRectangle:withSolidColor:` 797,
  `fillCircle:withSolidColor:` 108, `fillRectangle:withForm:` 14, `fillRectangle:withSurface:` 3;
- stroke (all `withSolidColor:`): `strokePath:` 1,058, `strokeRoundedRectangle:` 605, `strokeLine:` 572, `strokeRectangle:` 363,
  `strokeCircle:` 57; with box shadows (`…withBoxShadow:`) 67;
- text: `fillTextRun:withColor:strokeColor:` 2,418; native `SkiaParagraph>>paintOn:at:` 113;
- bitmap: `fromForm:` 14.
Not reached in the sample: gradients, filters, masks, translucent layers, `BlSkiaSvgElement`, `composeDestOut`.

## Text runs
`BlTextElement` text reaches `SkiaTextPainter>>fillTextRun:withColor:strokeColor:` as a `SkiaTextRun`: `glyphs` (a `ByteArray` of 16-bit
little-endian glyph ids), `advance`, `bounds`, `font` (`SkiaFont`: `typeface familyName`, `typeface fontStyle weight`, `typeface isItalic`,
`size`). For Source Sans Pro and Source Code Pro the glyph ids equal the cmap of the GT font files, with no ligatures or kerning, and the
run advance equals the `hmtx` sum. Elements without a font family get `BlFont class>>defaultFamilyName` ('Helvetica Neue'), which the
platform resolves to a system font. Skia may report a weight that differs from the one asked for (asked 200, reported 275).
