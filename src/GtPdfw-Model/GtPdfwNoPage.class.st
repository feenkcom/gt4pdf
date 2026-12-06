"
I am the current page of a document writer when no page is open.
"
Class {
	#name : 'GtPdfwNoPage',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwNoPage >> addLink: aLinkAnnotation [
	GtPdfwWriterError signal: 'No page is open'
]

{ #category : 'writing' }
GtPdfwNoPage >> addPendingObject: aPendingObject [
	GtPdfwWriterError signal: 'No page is open'
]

{ #category : 'writing' }
GtPdfwNoPage >> appendContent: aByteArray [
	GtPdfwWriterError signal: 'No page is open'
]

{ #category : 'accessing' }
GtPdfwNoPage >> contentBytes [
	^ByteArray new
]

{ #category : 'accessing' }
GtPdfwNoPage >> contentSize [
	^0
]

{ #category : 'checking' }
GtPdfwNoPage >> ensureNoOpenPage [
	
]

{ #category : 'accessing' }
GtPdfwNoPage >> links [
	^#()
]

{ #category : 'printing' }
GtPdfwNoPage >> printOn: aStream [
	aStream nextPutAll: 'no page open'
]

{ #category : 'accessing' }
GtPdfwNoPage >> reference [
	^GtPdfwNull value
]

{ #category : 'accessing' }
GtPdfwNoPage >> resourceNames [
	^GtPdfwResourceNames new
]

{ #category : 'writing' }
GtPdfwNoPage >> writeWith: aDocumentWriter [
	GtPdfwWriterError signal: 'No page is open'
]
