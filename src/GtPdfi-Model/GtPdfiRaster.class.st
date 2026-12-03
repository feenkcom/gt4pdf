"
I am the PNG image of a page rendered by the backend, with its scale and pixel size. I serve as the canvas of a rendered page and compute a pixel diff with the raster of another page when both have the same size.
"
Class {
	#name : 'GtPdfiRaster',
	#superclass : 'Object',
	#instVars : [
		'pngBytes',
		'scale',
		'width',
		'height'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRaster class >> pngBytes: aByteArray scale: aScale width: aWidth height: aHeight [
	^self new
		setPngBytes: aByteArray
		scale: aScale
		width: aWidth
		height: aHeight
]

{ #category : 'drawing' }
GtPdfiRaster >> backdropDescription [
	^'B''s page at half opacity over A''s'
]

{ #category : 'drawing' }
GtPdfiRaster >> backdropFor: aPage [
	^self canvasFor: aPage
]

{ #category : 'rendering' }
GtPdfiRaster >> canvasFor: aPage [
	^self form asElement
]

{ #category : 'rendering' }
GtPdfiRaster >> canvasScale [
	^scale
]

{ #category : 'rendering' }
GtPdfiRaster >> displayOf: aCanvas for: aPage [
	^aCanvas
]

{ #category : 'rendering' }
GtPdfiRaster >> displayScale [
	^scale
]

{ #category : 'accessing' }
GtPdfiRaster >> form [
	^PNGReadWriter formFromStream: pngBytes readStream
]

{ #category : 'views' }
GtPdfiRaster >> gtImageFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Image';
		question: 'What does this raster image of the page look like?';
		priority: 10;
		stencil: [self form asElement asScrollableElement]
]

{ #category : 'accessing' }
GtPdfiRaster >> height [
	^height
]

{ #category : 'testing' }
GtPdfiRaster >> isPresent [
	^true
]

{ #category : 'diff' }
GtPdfiRaster >> pixelDiffFrom: aPage to: anotherPage [
	^anotherPage raster pixelDiffFrom: aPage withRaster: self to: anotherPage
]

{ #category : 'diff' }
GtPdfiRaster >> pixelDiffFrom: aPage withRaster: aRaster to: anotherPage [
	^(aRaster width = width and: [aRaster height = height])
		ifTrue: 
			[GtPdfiPixelDiff
				pageA: aPage
				pageB: anotherPage
				cells: (GtPdfiPixelDiff differingCellsOf: aRaster form and: self form)]
		ifFalse: 
			[GtPdfiNoPixelDiff
				reason: 'the rasters differ in size: ' , aRaster printString , ' and '
						, self printString]
]

{ #category : 'accessing' }
GtPdfiRaster >> pngBytes [
	^pngBytes
]

{ #category : 'printing' }
GtPdfiRaster >> printOn: aStream [
	aStream
		nextPutAll: 'raster ';
		print: width;
		nextPut: $x;
		print: height;
		nextPutAll: ' at scale ';
		print: scale
]

{ #category : 'views' }
GtPdfiRaster >> rasterElementFor: aPage [
	^self form asElement
]

{ #category : 'accessing' }
GtPdfiRaster >> scale [
	^scale
]

{ #category : 'initialization' }
GtPdfiRaster >> setPngBytes: aByteArray scale: aScale width: aWidth height: aHeight [
	pngBytes := aByteArray.
	scale := aScale.
	width := aWidth.
	height := aHeight
]

{ #category : 'views' }
GtPdfiRaster >> thumbnailElement [
	^(self form scaledToSize: 48 @ 48) asElement
]

{ #category : 'accessing' }
GtPdfiRaster >> width [
	^width
]
