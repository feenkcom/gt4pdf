"
I am a quote: blocks indented in the quote style, with a bar on their left on every page.
"
Class {
	#name : 'GtPdfwQuoteBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'blocks'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwQuoteBlock class >> blocks: aCollection [
	^self new setBlocks: aCollection asArray
]

{ #category : 'layout' }
GtPdfwQuoteBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addQuote: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwQuoteBlock >> blocks [
	^blocks
]

{ #category : 'accessing' }
GtPdfwQuoteBlock >> children [
	^blocks
]

{ #category : 'accessing' }
GtPdfwQuoteBlock >> kindName [
	^'quote'
]

{ #category : 'initialization' }
GtPdfwQuoteBlock >> setBlocks: anArray [
	blocks := anArray
]

{ #category : 'accessing' }
GtPdfwQuoteBlock >> summaryText [
	^blocks size printString , ' blocks'
]

{ #category : 'copying' }
GtPdfwQuoteBlock >> withOrigin: anOrigin [
	"A quote and its blocks come from one source: they share the origin"
	^(super withOrigin: anOrigin)
		setBlocks: (blocks collect: [:each | each withOrigin: anOrigin])
]
