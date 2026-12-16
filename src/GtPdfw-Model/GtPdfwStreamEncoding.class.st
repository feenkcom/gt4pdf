"
I am the abstract encoding a stream is given. A GtPdfwResolvedEncoding encodes the data; a request (GtPdfwContentRequest, GtPdfwFlateRequest) only resolves, with the write mode, to the resolved encoding the stream is written with.
"
Class {
	#name : 'GtPdfwStreamEncoding',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwStreamEncoding >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwStreamEncoding >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'encoding' }
GtPdfwStreamEncoding >> resolvedFor: aByteArray mode: aWriteMode [
	"The encoding the stream is written with, a GtPdfwResolvedEncoding"
	self subclassResponsibility
]
