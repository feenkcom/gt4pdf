"
I stand for the absence of an information dictionary: the trailer then has no /Info entry.
"
Class {
	#name : 'GtPdfwNoDocumentInformation',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwNoDocumentInformation >> addAsInfoTo: aDictionary [
	
]

{ #category : 'commands' }
GtPdfwNoDocumentInformation >> flowCommands [
	"WRITER.md §W8.7: no information command without information"
	^#()
]

{ #category : 'printing' }
GtPdfwNoDocumentInformation >> printOn: aStream [
	aStream nextPutAll: 'no information'
]

{ #category : 'writing' }
GtPdfwNoDocumentInformation >> writeOn: aFileWriter [
	^self
]

{ #category : 'writing' }
GtPdfwNoDocumentInformation >> writeXmpPropertiesOn: aStream [
	
]
