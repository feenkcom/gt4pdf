"
I stand for a page that the backend failed to extract: its page file is missing and the run record lists it as failed. I have no sources, events or raster, answer a GtPdfiNoRendering, take the device bounds from the media box and add a GtPdfiBackendFailedFinding.
"
Class {
	#name : 'GtPdfiFailedPageDump',
	#superclass : 'Object',
	#instVars : [
		'number',
		'file'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFailedPageDump class >> number: aNumber file: aFileName [
	^self new setNumber: aNumber file: aFileName
]

{ #category : 'cross-check' }
GtPdfiFailedPageDump >> addCrossCheckOf: aPageContents to: aDocument [
]

{ #category : 'document' }
GtPdfiFailedPageDump >> addFindingsFor: aPage to: aDocument [
	aDocument addFinding: (GtPdfiBackendFailedFinding
				subject: aPage
				range: GtPdfiNoRange new
				description: 'the backend crashed on page ' , number printString)
]

{ #category : 'accessing' }
GtPdfiFailedPageDump >> annotationSources [
	^#()
]

{ #category : 'document' }
GtPdfiFailedPageDump >> annotationsFor: aPage [
	^aPage document annotationsFromAnnotsOf: aPage
]

{ #category : 'document' }
GtPdfiFailedPageDump >> deviceBoundsFor: aPage [
	^aPage mediaBoxBounds
]

{ #category : 'accessing' }
GtPdfiFailedPageDump >> events [
	^#()
]

{ #category : 'accessing' }
GtPdfiFailedPageDump >> file [
	^file
]

{ #category : 'views' }
GtPdfiFailedPageDump >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'The backend crashed while extracting page '
				, number printString , ' ('
				, file , '); the page has no sources.'
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Why does this page have no backend sources?';
		yourself
]

{ #category : 'testing' }
GtPdfiFailedPageDump >> isFailed [
	^true
]

{ #category : 'accessing' }
GtPdfiFailedPageDump >> number [
	^number
]

{ #category : 'document' }
GtPdfiFailedPageDump >> pageFor: aDocument walked: aCollection [
	^GtPdfiPage
		document: aDocument
		number: number
		object: (aCollection at: number ifAbsent: [GtPdfiMissingObject number: 0])
		pageDump: self
]

{ #category : 'printing' }
GtPdfiFailedPageDump >> printOn: aStream [
	aStream
		nextPutAll: 'failed page ';
		print: number
]

{ #category : 'accessing' }
GtPdfiFailedPageDump >> raster [
	^GtPdfiNoRaster new
]

{ #category : 'rendering' }
GtPdfiFailedPageDump >> renderingFor: aPage [
	^GtPdfiNoRendering new
]

{ #category : 'initialization' }
GtPdfiFailedPageDump >> setNumber: aNumber file: aFileName [
	number := aNumber.
	file := aFileName
]

{ #category : 'accessing' }
GtPdfiFailedPageDump >> sources [
	^#()
]

{ #category : 'document' }
GtPdfiFailedPageDump >> userToDeviceFor: aPage [
	^aPage flippedMediaBoxMatrix
]
