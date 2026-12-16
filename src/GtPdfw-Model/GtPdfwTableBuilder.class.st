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
	header := GtPdfwTableRow
				cells: (self cellsOf: aCollectionOfStrings style: style tableHeaderStyle)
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
	rows add: (GtPdfwTableRow
				cells: (self cellsOf: aCollectionOfStrings style: style tableStyle))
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
