"
I am the abstract encoding a stream is written with: I encode its data and add the /Filter entry it needs. A request resolves to one of my subclasses.
"
Class {
	#name : 'GtPdfwResolvedEncoding',
	#superclass : 'GtPdfwStreamEncoding',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'encoding' }
GtPdfwResolvedEncoding >> addFilterTo: aDictionary [
	self subclassResponsibility
]

{ #category : 'encoding' }
GtPdfwResolvedEncoding >> encode: aByteArray [
	self subclassResponsibility
]

{ #category : 'encoding' }
GtPdfwResolvedEncoding >> resolvedFor: aByteArray mode: aWriteMode [
	^self
]
