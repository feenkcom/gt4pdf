"
I am the absent raster of a page, from a page dump without raster, a failed page dump or a page without dump. I draw the page from the geometry of its events at twice its size in points, put no picture behind the glyph boxes, and answer a GtPdfiNoPixelDiff when asked for a pixel diff.
"
Class {
	#name : 'GtPdfiNoRaster',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'drawing' }
GtPdfiNoRaster >> backdropDescription [
	^'no raster, only the glyph boxes'
]

{ #category : 'drawing' }
GtPdfiNoRaster >> backdropFor: aPage [
	"Without a raster there is no picture of the page behind the glyph boxes"
	^BlElement new
]

{ #category : 'rendering' }
GtPdfiNoRaster >> canvasFor: aPage [
	^GtPdfiViewSupport geometryOf: aPage
]

{ #category : 'rendering' }
GtPdfiNoRaster >> canvasScale [
	^1
]

{ #category : 'rendering' }
GtPdfiNoRaster >> displayOf: aCanvas for: aPage [
	^GtPdfiViewSupport zoom: aCanvas
		extent: (GtPdfiViewSupport pageExtentOf: aPage)
]

{ #category : 'rendering' }
GtPdfiNoRaster >> displayScale [
	"The drawn page is shown at twice its size in points, as by displayOf:for:"
	^2
]

{ #category : 'testing' }
GtPdfiNoRaster >> isPresent [
	^false
]

{ #category : 'diff' }
GtPdfiNoRaster >> pixelDiffFrom: aPage to: anotherPage [
	^GtPdfiNoPixelDiff
		reason: aPage printString , ' of ' , aPage document name , ' has no raster'
]

{ #category : 'diff' }
GtPdfiNoRaster >> pixelDiffFrom: aPage withRaster: aRaster to: anotherPage [
	^GtPdfiNoPixelDiff
		reason: anotherPage printString , ' of ' , anotherPage document name
				, ' has no raster'
]

{ #category : 'printing' }
GtPdfiNoRaster >> printOn: aStream [
	aStream nextPutAll: 'no raster'
]

{ #category : 'views' }
GtPdfiNoRaster >> rasterElementFor: aPage [
	^GtPdfiViewSupport drawingOf: aPage
]

{ #category : 'accessing' }
GtPdfiNoRaster >> scale [
	^1
]

{ #category : 'views' }
GtPdfiNoRaster >> thumbnailElement [
	^(BrLabel new)
		aptitude: BrGlamorousLabelAptitude;
		text: 'no raster'
]
