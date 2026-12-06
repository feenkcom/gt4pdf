"
I build a table block from a header row and rows.
"
Class {
	#name : 'GtPdfwTableBuilder',
	#superclass : 'Object',
	#instVars : [
		'style',
		'header',
		'rows'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTableBuilder class >> style: aStyle [
	^self new setStyle: aStyle
]

{ #category : 'private' }
GtPdfwTableBuilder >> cellsOf: aCollectionOfStrings style: anInlineStyle [
	^aCollectionOfStrings
		collect: [:each | {GtPdfwTextRun string: each style: anInlineStyle}]
]

{ #category : 'building' }
GtPdfwTableBuilder >> header: aCollectionOfStrings [
	self headerCells: (self cellsOf: aCollectionOfStrings
				style: style tableHeaderStyle)
]

{ #category : 'building' }
GtPdfwTableBuilder >> headerCells: aCollectionOfRunCollections [
	header := GtPdfwTableRow cells: aCollectionOfRunCollections
]

{ #category : 'printing' }
GtPdfwTableBuilder >> printOn: aStream [
	aStream
		nextPutAll: 'table builder, ';
		print: rows size;
		nextPutAll: ' rows'
]

{ #category : 'building' }
GtPdfwTableBuilder >> row: aCollectionOfStrings [
	self
		rowCells: (self cellsOf: aCollectionOfStrings style: style tableStyle)
]

{ #category : 'building' }
GtPdfwTableBuilder >> rowCells: aCollectionOfRunCollections [
	rows add: (GtPdfwTableRow cells: aCollectionOfRunCollections)
]

{ #category : 'initialization' }
GtPdfwTableBuilder >> setStyle: aStyle [
	style := aStyle.
	header := GtPdfwNoTableRow new.
	rows := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwTableBuilder >> tableBlock [
	^GtPdfwTableBlock header: header rows: rows
]
