"
I am the abstract encoding of a stream's data: I encode the data and add the /Filter entry it needs.
"
Class {
	#name : 'GtPdfwStreamEncoding',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'encoding' }
GtPdfwStreamEncoding >> addFilterTo: aDictionary [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwStreamEncoding >> description [
	self subclassResponsibility
]

{ #category : 'encoding' }
GtPdfwStreamEncoding >> encode: aByteArray [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwStreamEncoding >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'encoding' }
GtPdfwStreamEncoding >> resolvedFor: aByteArray mode: aWriteMode [
	^self
]
