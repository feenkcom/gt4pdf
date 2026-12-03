"
I am the page dump of a page of a document without a backend layer. I have no events, sources or annotation sources and add no findings; I answer a GtPdfiNoRaster and a GtPdfiNoRendering, and the page takes its annotations from /Annots, its device bounds from the media box and its user to device matrix from the flipped media box.
"
Class {
	#name : 'GtPdfiNoPageDump',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'cross-check' }
GtPdfiNoPageDump >> addCrossCheckOf: aPageContents to: aDocument [
]

{ #category : 'document' }
GtPdfiNoPageDump >> addFindingsFor: aPage to: aDocument [
]

{ #category : 'accessing' }
GtPdfiNoPageDump >> annotationSources [
	^#()
]

{ #category : 'document' }
GtPdfiNoPageDump >> annotationsFor: aPage [
	^aPage document annotationsFromAnnotsOf: aPage
]

{ #category : 'document' }
GtPdfiNoPageDump >> deviceBoundsFor: aPage [
	^aPage mediaBoxBounds
]

{ #category : 'accessing' }
GtPdfiNoPageDump >> events [
	^#()
]

{ #category : 'views' }
GtPdfiNoPageDump >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'The document has no backend layer, so the page has no dump.'
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Why does this page have no page dump?';
		yourself
]

{ #category : 'testing' }
GtPdfiNoPageDump >> isFailed [
	^false
]

{ #category : 'printing' }
GtPdfiNoPageDump >> printOn: aStream [
	aStream nextPutAll: 'no page dump (no backend layer)'
]

{ #category : 'accessing' }
GtPdfiNoPageDump >> raster [
	^GtPdfiNoRaster new
]

{ #category : 'rendering' }
GtPdfiNoPageDump >> renderingFor: aPage [
	^GtPdfiNoRendering new
]

{ #category : 'accessing' }
GtPdfiNoPageDump >> sources [
	^#()
]

{ #category : 'document' }
GtPdfiNoPageDump >> userToDeviceFor: aPage [
	^aPage flippedMediaBoxMatrix
]
