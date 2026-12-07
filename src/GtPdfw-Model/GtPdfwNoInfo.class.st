"
I stand for the absence of an information dictionary: the trailer then has no /Info entry.
"
Class {
	#name : 'GtPdfwNoInfo',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwNoInfo >> addAsInfoTo: aDictionary [
	
]

{ #category : 'commands' }
GtPdfwNoInfo >> flowCommands [
	"WRITER.md §W8.7: no information command without information"
	^#()
]

{ #category : 'printing' }
GtPdfwNoInfo >> printOn: aStream [
	aStream nextPutAll: 'no information'
]

{ #category : 'writing' }
GtPdfwNoInfo >> writeOn: aFileWriter [
	^self
]

{ #category : 'writing' }
GtPdfwNoInfo >> writeXmpPropertiesOn: aStream [
	
]
