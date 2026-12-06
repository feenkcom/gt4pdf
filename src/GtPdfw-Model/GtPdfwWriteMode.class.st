"
I am the abstract write mode of a document: how dictionaries are laid out and whether content streams are compressed.
"
Class {
	#name : 'GtPdfwWriteMode',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwWriteMode >> commentLineOf: aDescription index: anInteger [
	self subclassResponsibility
]

{ #category : 'writing' }
GtPdfwWriteMode >> contentEncoding [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwWriteMode >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwWriteMode >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'writing' }
GtPdfwWriteMode >> writeDictionary: aDictionary on: aByteSink [
	self subclassResponsibility
]
