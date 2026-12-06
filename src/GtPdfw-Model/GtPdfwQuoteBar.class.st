"
I am the bar of one quote: its block and its left edge.
"
Class {
	#name : 'GtPdfwQuoteBar',
	#superclass : 'Object',
	#instVars : [
		'block',
		'left'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwQuoteBar class >> block: aQuoteBlock left: aNumber [
	^self new setBlock: aQuoteBlock left: aNumber
]

{ #category : 'accessing' }
GtPdfwQuoteBar >> block [
	^block
]

{ #category : 'accessing' }
GtPdfwQuoteBar >> left [
	^left
]

{ #category : 'printing' }
GtPdfwQuoteBar >> printOn: aStream [
	aStream
		nextPutAll: 'bar of ';
		print: block
]

{ #category : 'initialization' }
GtPdfwQuoteBar >> setBlock: aQuoteBlock left: aNumber [
	block := aQuoteBlock.
	left := aNumber
]
