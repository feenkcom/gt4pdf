"
I stand for the missing sibling of the first or last outline item: no /Prev or /Next is written.
"
Class {
	#name : 'GtPdfwNoOutlineItem',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwNoOutlineItem >> addReferenceAt: aKey to: aDictionary references: aReferenceDictionary [
	
]

{ #category : 'printing' }
GtPdfwNoOutlineItem >> printOn: aStream [
	aStream nextPutAll: 'no outline item'
]
