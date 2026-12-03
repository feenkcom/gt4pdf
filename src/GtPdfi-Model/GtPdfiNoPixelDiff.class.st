"
I stand for the pixel diff of two pages that cannot be compared because a page has no raster or the rasters differ in size, and keep the reason. I have no cells, cell areas or pixel layers, and my view explains how to build documents with rasters.
"
Class {
	#name : 'GtPdfiNoPixelDiff',
	#superclass : 'Object',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiNoPixelDiff class >> reason: aString [
	^self new setReason: aString
]

{ #category : 'areas' }
GtPdfiNoPixelDiff >> cellAreas [
	^#()
]

{ #category : 'accessing' }
GtPdfiNoPixelDiff >> cells [
	^#()
]

{ #category : 'views' }
GtPdfiNoPixelDiff >> gtPixelCellsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'There is no pixel diff: ' , reason
				, '. Build both documents with GtPdfiMutoolBackend default (or rasterScale: 1) to compare their rasters.'
		on: aView
		title: 'Pixel cells'
		priority: 10)
		question: 'Why is there no pixel diff for this page, and how do I get one?';
		yourself
]

{ #category : 'views' }
GtPdfiNoPixelDiff >> pixelLayers [
	^#()
]

{ #category : 'printing' }
GtPdfiNoPixelDiff >> printOn: aStream [
	aStream
		nextPutAll: 'no pixel diff: ';
		nextPutAll: reason
]

{ #category : 'accessing' }
GtPdfiNoPixelDiff >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfiNoPixelDiff >> setReason: aString [
	reason := aString
]

{ #category : 'printing' }
GtPdfiNoPixelDiff >> summaryDescription [
	^'no pixel diff'
]
