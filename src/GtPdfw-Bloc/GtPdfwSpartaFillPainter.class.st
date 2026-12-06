"
I record the fills of the recording canvas: solid colours as fill commands, forms and Skia images on rectangles as image commands, other paints as fallback features.
"
Class {
	#name : 'GtPdfwSpartaFillPainter',
	#superclass : 'SpartaFillPainter',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'private' }
GtPdfwSpartaFillPainter >> fallBack: aString [
	canvas fallBack: aString
]

{ #category : 'private' }
GtPdfwSpartaFillPainter >> fill: aPath withColor: aColor rule: aFillRule [
	canvas
		fill: aPath
		color: (canvas colorOf: aColor options: self ensuredDrawOptions)
		rule: aFillRule
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillCircle: aSpartaCircle withForm: aForm [
	self fallBack: 'a form painted on a shape that is not a rectangle'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillCircle: aSpartaCircle withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillCircle: aSpartaCircle withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillCircle: aSpartaCircle withSolidColor: aColor [
	self
		fill: (canvas circlePath: aSpartaCircle)
		withColor: aColor
		rule: GtPdfwNonZeroRule new
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillCircle: aSpartaCircle withSurface: aSurfacePaint [
	self fallBack: 'a surface painted on a shape that is not a rectangle'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillPath: aSpartaPath withForm: aForm [
	self fallBack: 'a form painted on a shape that is not a rectangle'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillPath: aSpartaPath withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillPath: aSpartaPath withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillPath: aSpartaPath withSolidColor: aColor [
	self
		fill: aSpartaPath path
		withColor: aColor
		rule: aSpartaPath rule
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillPath: aSpartaPath withSurface: aSurfacePaint [
	self fallBack: 'a surface painted on a shape that is not a rectangle'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRectangle: aRectangle withForm: aForm [
	"WRITER.md §W11.8: Forms become raster images, drawn at the rectangle's origin in their own size, as Skia does"
	self ensuredDrawOptions alpha < 1
		ifTrue: [^self fallBack: 'a translucent image'].
	canvas image: (GtPdfwRasterImage form: aForm)
		in: (aRectangle left @ aRectangle top extent: aForm extent)
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRectangle: aRectangle withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRectangle: aRectangle withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRectangle: aRectangle withSolidColor: aColor [
	self
		fill: (canvas rectanglePath: aRectangle)
		withColor: aColor
		rule: GtPdfwNonZeroRule new
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRectangle: aRectangle withSurface: aSurfacePaint [
	"WRITER.md §W11.8: Skia images become raster images"
	| form |
	self ensuredDrawOptions alpha < 1
		ifTrue: [^self fallBack: 'a translucent image'].
	form := aSurfacePaint surface asForm.
	canvas image: (GtPdfwRasterImage form: form)
		in: (aRectangle left @ aRectangle top extent: form extent)
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRoundedRectangle: aSpartaRoundedRectangle withForm: aForm [
	self fallBack: 'a form painted on a shape that is not a rectangle'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRoundedRectangle: aSpartaRoundedRectangle withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRoundedRectangle: aSpartaRoundedRectangle withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRoundedRectangle: aSpartaRoundedRectangle withSolidColor: aColor [
	self
		fill: (canvas roundedRectanglePath: aSpartaRoundedRectangle)
		withColor: aColor
		rule: GtPdfwNonZeroRule new
]

{ #category : 'drawing' }
GtPdfwSpartaFillPainter >> fillRoundedRectangle: aSpartaRoundedRectangle withSurface: aSurfacePaint [
	self fallBack: 'a surface painted on a shape that is not a rectangle'
]
