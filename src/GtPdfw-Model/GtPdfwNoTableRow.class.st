"
I am the header row of a table that has none.
"
Class {
	#name : 'GtPdfwNoTableRow',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoTableRow >> asHeaderRows [
	^#()
]

{ #category : 'printing' }
GtPdfwNoTableRow >> printOn: aStream [
	aStream nextPutAll: 'no header row'
]
