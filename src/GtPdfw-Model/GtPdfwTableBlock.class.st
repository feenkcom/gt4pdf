"
I am a table: an optional header row (or GtPdfwNoTableRow) and rows of cells, each cell inline runs; my columns are equal.
"
Class {
	#name : 'GtPdfwTableBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'header',
		'rows'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTableBlock class >> header: aTableRowOrNoTableRow rows: aCollection [
	^self new setHeader: aTableRowOrNoTableRow rows: aCollection asArray
]

{ #category : 'layout' }
GtPdfwTableBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addTable: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwTableBlock >> columnCount [
	"WRITER.md §W8.4: a missing cell is empty"
	^header asHeaderRows , rows inject: 0
		into: [:max :each | max max: each cells size]
]

{ #category : 'accessing' }
GtPdfwTableBlock >> header [
	^header
]

{ #category : 'accessing' }
GtPdfwTableBlock >> kindName [
	^'table'
]

{ #category : 'accessing' }
GtPdfwTableBlock >> rows [
	^rows
]

{ #category : 'initialization' }
GtPdfwTableBlock >> setHeader: aTableRowOrNoTableRow rows: anArray [
	header := aTableRowOrNoTableRow.
	rows := anArray
]

{ #category : 'accessing' }
GtPdfwTableBlock >> summaryText [
	^header asHeaderRows size printString , ' header and '
		, rows size printString , ' rows, '
		, self columnCount printString , ' columns'
]
