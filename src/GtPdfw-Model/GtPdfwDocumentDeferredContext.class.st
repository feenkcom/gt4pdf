"
I answer the page indexes of destinations and the page labels from a document writer.
"
Class {
	#name : 'GtPdfwDocumentDeferredContext',
	#superclass : 'GtPdfwDeferredContext',
	#instVars : [
		'documentWriter'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDocumentDeferredContext class >> on: aDocumentWriter [
	^self new setDocumentWriter: aDocumentWriter
]

{ #category : 'accessing' }
GtPdfwDocumentDeferredContext >> destinationPageIndexOf: aName [
	^documentWriter destinationPageIndexOf: aName
]

{ #category : 'accessing' }
GtPdfwDocumentDeferredContext >> labelTextOfPageIndex: anInteger [
	^documentWriter labelTextOfPageIndex: anInteger
]

{ #category : 'printing' }
GtPdfwDocumentDeferredContext >> printOn: aStream [
	aStream
		nextPutAll: 'deferred context of ';
		print: documentWriter
]

{ #category : 'initialization' }
GtPdfwDocumentDeferredContext >> setDocumentWriter: aDocumentWriter [
	documentWriter := aDocumentWriter
]
