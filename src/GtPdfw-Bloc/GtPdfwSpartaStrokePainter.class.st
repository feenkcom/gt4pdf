"
I record the strokes of the recording canvas: solid colours as stroke commands with their stroke style, box shadows and other paints as fallback features.
"
Class {
	#name : 'GtPdfwSpartaStrokePainter',
	#superclass : 'SpartaStrokePainter',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'private' }
GtPdfwSpartaStrokePainter >> fallBack: aString [
	canvas fallBack: aString
]

{ #category : 'private' }
GtPdfwSpartaStrokePainter >> stroke: aPath withColor: aColor [
	canvas
		stroke: aPath
		color: (canvas colorOf: aColor options: self ensuredDrawOptions)
		style: self ensuredStrokeOptions strokeStyle
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeCircle: aSpartaCircle withBoxShadow: aShadow [
	self fallBack: 'a box shadow'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeCircle: aSpartaCircle withForm: aForm [
	self fallBack: 'a stroke painted with a form'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeCircle: aSpartaCircle withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeCircle: aSpartaCircle withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeCircle: aSpartaCircle withSolidColor: aColor [
	self stroke: (canvas circlePath: aSpartaCircle) withColor: aColor
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeCircle: aSpartaCircle withSurface: aSurfacePaint [
	self fallBack: 'a stroke painted with a surface'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeLine: aSpartaLine withBoxShadow: aShadow [
	self fallBack: 'a box shadow'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeLine: aSpartaLine withForm: aForm [
	self fallBack: 'a stroke painted with a form'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeLine: aSpartaLine withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeLine: aSpartaLine withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeLine: aSpartaLine withSolidColor: aColor [
	self stroke: (canvas linePath: aSpartaLine) withColor: aColor
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeLine: aSpartaLine withSurface: aSurfacePaint [
	self fallBack: 'a stroke painted with a surface'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokePath: aSpartaPath withBoxShadow: aShadow [
	self fallBack: 'a box shadow'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokePath: aSpartaPath withForm: aForm [
	self fallBack: 'a stroke painted with a form'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokePath: aSpartaPath withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokePath: aSpartaPath withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokePath: aSpartaPath withSolidColor: aColor [
	self stroke: aSpartaPath path withColor: aColor
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokePath: aSpartaPath withSurface: aSurfacePaint [
	self fallBack: 'a stroke painted with a surface'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRectangle: aRectangle withBoxShadow: aShadow [
	self fallBack: 'a box shadow'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRectangle: aRectangle withForm: aForm [
	self fallBack: 'a stroke painted with a form'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRectangle: aRectangle withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRectangle: aRectangle withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRectangle: aRectangle withSolidColor: aColor [
	self stroke: (canvas rectanglePath: aRectangle) withColor: aColor
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRectangle: aRectangle withSurface: aSurfacePaint [
	self fallBack: 'a stroke painted with a surface'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRoundedRectangle: aSpartaRoundedRectangle withBoxShadow: aShadow [
	self fallBack: 'a box shadow'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRoundedRectangle: aSpartaRoundedRectangle withForm: aForm [
	self fallBack: 'a stroke painted with a form'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRoundedRectangle: aSpartaRoundedRectangle withLinearGradient: aGradient [
	self fallBack: 'a linear gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRoundedRectangle: aSpartaRoundedRectangle withRadialGradient: aGradient [
	self fallBack: 'a radial gradient'
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRoundedRectangle: aSpartaRoundedRectangle withSolidColor: aColor [
	self stroke: (canvas roundedRectanglePath: aSpartaRoundedRectangle)
		withColor: aColor
]

{ #category : 'drawing' }
GtPdfwSpartaStrokePainter >> strokeRoundedRectangle: aSpartaRoundedRectangle withSurface: aSurfacePaint [
	self fallBack: 'a stroke painted with a surface'
]
