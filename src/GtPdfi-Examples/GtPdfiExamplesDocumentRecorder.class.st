"
I am a recorder for examples: I keep the documents a recording hands me.
"
Class {
	#name : 'GtPdfiExamplesDocumentRecorder',
	#superclass : 'Object',
	#instVars : [
		'documents'
	],
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'accessing' }
GtPdfiExamplesDocumentRecorder >> documents [
	^documents asArray
]

{ #category : 'initialization' }
GtPdfiExamplesDocumentRecorder >> initialize [
	super initialize.
	documents := OrderedCollection new
]

{ #category : 'recording' }
GtPdfiExamplesDocumentRecorder >> recordDocument: aDocument backend: aBackend [
	documents add: aDocument
]
