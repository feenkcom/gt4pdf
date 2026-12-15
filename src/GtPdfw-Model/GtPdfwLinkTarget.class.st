"
I am the abstract target of a link: I describe myself and add my entry to the link annotation.
"
Class {
	#name : 'GtPdfwLinkTarget',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwLinkTarget >> addEntryTo: anAnnotationDictionary [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLinkTarget >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwLinkTarget >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'writing' }
GtPdfwLinkTarget >> registerWith: aDocumentWriter originSummary: anOriginSummary [
	self subclassResponsibility
]
