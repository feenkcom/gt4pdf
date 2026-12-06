"
I am a row of a table: an array of cells, each an array of inline runs.
"
Class {
	#name : 'GtPdfwTableRow',
	#superclass : 'Object',
	#instVars : [
		'cells'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTableRow class >> cells: aCollection [
	"Each cell is a collection of inline runs"
	^self new setCells: (aCollection collect: [:each | each asArray]) asArray
]

{ #category : 'accessing' }
GtPdfwTableRow >> asHeaderRows [
	^{self}
]

{ #category : 'accessing' }
GtPdfwTableRow >> cellAt: anIndex [
	"WRITER.md §W8.4: a missing cell is empty"
	^anIndex <= cells size ifTrue: [cells at: anIndex] ifFalse: [#()]
]

{ #category : 'accessing' }
GtPdfwTableRow >> cells [
	^cells
]

{ #category : 'printing' }
GtPdfwTableRow >> printOn: aStream [
	aStream
		nextPutAll: 'row of ';
		print: cells size;
		nextPutAll: ' cells'
]

{ #category : 'initialization' }
GtPdfwTableRow >> setCells: anArray [
	cells := anArray
]
