"
I stand for no pending page label: the next page starts no label range.
"
Class {
	#name : 'GtPdfwNoPageLabel',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwNoPageLabel >> printOn: aStream [
	aStream nextPutAll: 'no page label'
]

{ #category : 'writing' }
GtPdfwNoPageLabel >> startAt: aPageIndex in: aDocumentWriter [
	
]
