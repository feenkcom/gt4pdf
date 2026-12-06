"
I build the items of a list.
"
Class {
	#name : 'GtPdfwListBuilder',
	#superclass : 'Object',
	#instVars : [
		'style',
		'chapterSource',
		'paragraphStyle',
		'items'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwListBuilder class >> style: aStyle chapterSource: aChapterSource paragraphStyle: anInlineStyle [
	^self new
		setStyle: aStyle
		chapterSource: aChapterSource
		paragraphStyle: anInlineStyle
]

{ #category : 'building' }
GtPdfwListBuilder >> item: aString [
	self
		itemDo: [:flow | flow paragraph: [:paragraph | paragraph text: aString]]
]

{ #category : 'building' }
GtPdfwListBuilder >> itemDo: aBlock [
	"aBlock receives a flow builder for the blocks of the item"
	| inner |
	inner := GtPdfwFlowBuilder
				style: style
				chapterSource: chapterSource
				paragraphStyle: paragraphStyle.
	aBlock value: inner.
	items add: (GtPdfwListItem blocks: inner blocks)
]

{ #category : 'accessing' }
GtPdfwListBuilder >> items [
	^items asArray
]

{ #category : 'printing' }
GtPdfwListBuilder >> printOn: aStream [
	aStream
		nextPutAll: 'list builder, ';
		print: items size;
		nextPutAll: ' items'
]

{ #category : 'initialization' }
GtPdfwListBuilder >> setStyle: aStyle chapterSource: aChapterSource paragraphStyle: anInlineStyle [
	style := aStyle.
	chapterSource := aChapterSource.
	paragraphStyle := anInlineStyle.
	items := OrderedCollection new
]
