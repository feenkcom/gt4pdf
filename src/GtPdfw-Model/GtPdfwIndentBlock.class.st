"
I am one nesting level of blocks, indented up to the style's maximum number of levels.
"
Class {
	#name : 'GtPdfwIndentBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'blocks'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwIndentBlock class >> blocks: aCollection [
	^self new setBlocks: aCollection asArray
]

{ #category : 'layout' }
GtPdfwIndentBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addIndent: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwIndentBlock >> blocks [
	^blocks
]

{ #category : 'accessing' }
GtPdfwIndentBlock >> children [
	^blocks
]

{ #category : 'accessing' }
GtPdfwIndentBlock >> kindName [
	^'indent'
]

{ #category : 'initialization' }
GtPdfwIndentBlock >> setBlocks: anArray [
	blocks := anArray
]

{ #category : 'accessing' }
GtPdfwIndentBlock >> summaryText [
	^blocks size printString , ' blocks'
]
