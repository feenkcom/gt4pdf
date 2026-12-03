"
I am the content source of a form XObject shown on its own, not invoked by any Do. I use the form's own /Resources or none, start from the initial state with CTM = /Matrix, and belong to no page rendering.
"
Class {
	#name : 'GtPdfiStandaloneFormContents',
	#superclass : 'GtPdfiContentSource',
	#instVars : [
		'form'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiStandaloneFormContents class >> form: aFormXObject [
	^self new setForm: aFormXObject
]

{ #category : 'accessing' }
GtPdfiStandaloneFormContents >> form [
	^form
]

{ #category : 'attribution' }
GtPdfiStandaloneFormContents >> rendering [
	"A form on its own is not invoked, so nothing of the page rendering belongs to it"
	^GtPdfiNoRendering new
]

{ #category : 'initialization' }
GtPdfiStandaloneFormContents >> setForm: aFormXObject [
	"A form shown on its own: its own /Resources, the initial state with CTM = /Matrix"
	form := aFormXObject.
	self
		setDocument: aFormXObject document
		resources: (aFormXObject
				resourcesOr: (GtPdfiResources emptyFor: aFormXObject document))
		bytes: aFormXObject decodedBytes
		depth: 1.
	self buildFrom: (GtPdfiGraphicsState ctm: aFormXObject matrix)
]

{ #category : 'accessing' }
GtPdfiStandaloneFormContents >> summaryItems [
	^{'Form' -> form}
]

{ #category : 'accessing' }
GtPdfiStandaloneFormContents >> title [
	^'form ' , form object number printString
		, ' contents (on its own, not invoked)'
]
