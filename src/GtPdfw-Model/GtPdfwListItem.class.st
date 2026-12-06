"
I am an item of a list: blocks whose first leaf carries the item's marker.
"
Class {
	#name : 'GtPdfwListItem',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'blocks'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwListItem class >> blocks: aCollection [
	^self new setBlocks: aCollection asArray
]

{ #category : 'layout' }
GtPdfwListItem >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addBlocks: blocks context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwListItem >> blocks [
	^blocks
]

{ #category : 'accessing' }
GtPdfwListItem >> children [
	^blocks
]

{ #category : 'accessing' }
GtPdfwListItem >> kindName [
	^'list item'
]

{ #category : 'initialization' }
GtPdfwListItem >> setBlocks: anArray [
	blocks := anArray
]

{ #category : 'accessing' }
GtPdfwListItem >> summaryText [
	^blocks size printString , ' blocks'
]

{ #category : 'copying' }
GtPdfwListItem >> withOrigin: anOrigin [
	^(super withOrigin: anOrigin)
		setBlocks: (blocks collect: [:each | each withOrigin: anOrigin])
]
