"
I draw a settled element at twice its logical size on a white Skia canvas and keep its pixels as an opaque RGB image.
"
Class {
	#name : 'GtPdfwRasterFigures',
	#superclass : 'GtPdfwFigurePolicy',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'drawing' }
GtPdfwRasterFigures >> channelOffsetsOf: aSkiaColorType [
	"The 1-based offsets of red, green and blue within a 4-byte pixel"
	^((Dictionary new)
		at: SkiaColorType BGRA8888 put: #(3 2 1);
		at: SkiaColorType RGBA8888 put: #(1 2 3);
		yourself) at: aSkiaColorType
			ifAbsent: 
				[GtPdfwWriterError
					signal: 'Unsupported Skia colour type ' , aSkiaColorType printString]
]

{ #category : 'drawing' }
GtPdfwRasterFigures >> figureOfElement: anElement bounds: aBlBounds pointsPerPixel: aNumber identity: aByteArray [
	| image samples |
	image := self snapshotOf: anElement bounds: aBlBounds.
	samples := self rgbSamplesOf: image.
	^GtPdfwFigure
		picture: (aByteArray isEmpty
				ifTrue: 
					[GtPdfwRasterImage
						rgb: samples
						width: image width
						height: image height]
				ifFalse: 
					[GtPdfwRasterImage
						rgb: samples
						width: image width
						height: image height
						identity: aByteArray])
		naturalSize: (self naturalSizeOf: aBlBounds pointsPerPixel: aNumber)
		problems: #()
]

{ #category : 'testing' }
GtPdfwRasterFigures >> ifExporting: anExportingBlock ifNot: aNotExportingBlock [
	^anExportingBlock value
]

{ #category : 'drawing' }
GtPdfwRasterFigures >> rgbSamplesOf: aSkiaImage [
	"Opaque pixels (drawn on white) in the colour type the image info gives, as RGB rows top to bottom"
	| data offsets rowBytes samples index |
	data := aSkiaImage data asByteArray.
	offsets := self channelOffsetsOf: aSkiaImage imageInfo colorType.
	rowBytes := data size // aSkiaImage height.
	samples := ByteArray new: aSkiaImage width * aSkiaImage height * 3.
	index := 0.
	0 to: aSkiaImage height - 1
		do: 
			[:y |
			0 to: aSkiaImage width - 1
				do: 
					[:x |
					| pixel |
					pixel := y * rowBytes + (x * 4).
					samples
						at: index + 1 put: (data at: pixel + offsets first);
						at: index + 2 put: (data at: pixel + offsets second);
						at: index + 3 put: (data at: pixel + offsets third).
					index := index + 3]].
	^samples
]

{ #category : 'accessing' }
GtPdfwRasterFigures >> scale [
	"WRITER.md §W11.7: raster figures are drawn at twice the logical size"
	^2
]

{ #category : 'drawing' }
GtPdfwRasterFigures >> snapshotOf: anElement bounds: aBlBounds [
	"WRITER.md §W11.7: white, then the element under a scale of 2 and a translation by the bounds' origin"
	| canvas |
	canvas := Bloc preferableSpartaCanvas
				extent: ((aBlBounds extent * self scale) ceiling max: 1 @ 1).
	(canvas fill)
		path: canvas bounds;
		paint: Color white;
		draw.
	canvas transform by: 
			[:aTransform |
			aTransform
				scaleBy: self scale asPoint;
				translateBy: aBlBounds origin negated]
		during: [anElement fullDrawOnSpartaCanvas: canvas].
	^canvas snapshot
]
