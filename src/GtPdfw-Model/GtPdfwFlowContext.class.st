"
I am where a leaf block is laid out: its left edge and available width, its nesting level and the quotes it is in.
"
Class {
	#name : 'GtPdfwFlowContext',
	#superclass : 'Object',
	#instVars : [
		'left',
		'width',
		'nesting',
		'quoteBars'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFlowContext class >> left: aLeft width: aWidth nesting: anInteger quoteBars: aCollection [
	^self new
		setLeft: aLeft
		width: aWidth
		nesting: anInteger
		quoteBars: aCollection asArray
]

{ #category : 'deriving' }
GtPdfwFlowContext >> inQuote: aQuoteBar [
	^GtPdfwFlowContext
		left: left
		width: width
		nesting: nesting
		quoteBars: (quoteBars copyWith: aQuoteBar)
]

{ #category : 'deriving' }
GtPdfwFlowContext >> indentedBy: aNumber [
	"WRITER.md §W8.4: indents add up"
	^GtPdfwFlowContext
		left: left + aNumber
		width: width - aNumber
		nesting: nesting
		quoteBars: quoteBars
]

{ #category : 'accessing' }
GtPdfwFlowContext >> left [
	^left
]

{ #category : 'deriving' }
GtPdfwFlowContext >> nestedBy: aNumber maximum: aMaximum [
	"WRITER.md §W8.1: nesting indents per level, at most aMaximum levels"
	^GtPdfwFlowContext
		left: (nesting < aMaximum ifTrue: [left + aNumber] ifFalse: [left])
		width: (nesting < aMaximum ifTrue: [width - aNumber] ifFalse: [width])
		nesting: nesting + 1
		quoteBars: quoteBars
]

{ #category : 'printing' }
GtPdfwFlowContext >> printOn: aStream [
	aStream
		nextPutAll: 'left ';
		nextPutAll: (GtPdfwDescriptionText real: left);
		nextPutAll: ' width ';
		nextPutAll: (GtPdfwDescriptionText real: width)
]

{ #category : 'accessing' }
GtPdfwFlowContext >> quoteBars [
	^quoteBars
]

{ #category : 'initialization' }
GtPdfwFlowContext >> setLeft: aLeft width: aWidth nesting: anInteger quoteBars: anArray [
	left := aLeft.
	width := aWidth.
	nesting := anInteger.
	quoteBars := anArray
]

{ #category : 'accessing' }
GtPdfwFlowContext >> width [
	^width
]
