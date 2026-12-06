"
I am a block of a flow document: a leaf the layout places (paragraph, heading, code, table, figure, placeholder, page break, anchor) or a container of blocks (list, list item, quote, indent). Every block has an origin and the views Blocks, Laid out and Origin.
"
Class {
	#name : 'GtPdfwBlock',
	#superclass : 'Object',
	#instVars : [
		'origin'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'views' }
GtPdfwBlock class >> treeOf: aBlock question: aString on: aView [
	^(aView columnedTree)
		title: 'Blocks';
		question: aString;
		priority: 10;
		items: aBlock;
		children: [:each | each children];
		expandUpTo: 3;
		column: 'Block'
			text: [:each | each kindName]
			width: 120;
		column: 'Content' text: [:each | each summaryText]
]

{ #category : 'layout' }
GtPdfwBlock >> addUnitsTo: aLayout context: aFlowContext [
	self subclassResponsibility
]

{ #category : 'views' }
GtPdfwBlock >> chainEntriesAtLine: anIndex [
	^
	{
	{'block'.
	self descriptionAtLine: anIndex.
	self}}
]

{ #category : 'accessing' }
GtPdfwBlock >> children [
	^#()
]

{ #category : 'printing' }
GtPdfwBlock >> descriptionAtLine: anIndex [
	^self kindName , ' ' , self summaryText , ', line ' , anIndex printString
]

{ #category : 'views' }
GtPdfwBlock >> gtBlocksFor: aView [
	<gtView>
	^GtPdfwBlock
		treeOf: [{self}]
		question: 'Which blocks make up this block, nested as they are laid out?'
		on: aView
]

{ #category : 'views' }
GtPdfwBlock >> gtLaidOutFor: aView [
	"Laid out alone, with the default style on A4"
	<gtView>
	^GtPdfwLaidOutPage
		listOf: [GtPdfwLayout default pagesOfBlocks: {self}]
		question: 'Onto which pages, and into which boxes, is this block laid out alone, with the default style on A4?'
		on: aView
]

{ #category : 'views' }
GtPdfwBlock >> gtOriginFor: aView [
	<gtView>
	^(aView forward)
		title: 'Origin';
		question: 'From which snippet and page does this block come?';
		priority: 30;
		object: [origin];
		view: #gtChainFor:
]

{ #category : 'initialization' }
GtPdfwBlock >> initialize [
	super initialize.
	origin := GtPdfwNoOrigin new
]

{ #category : 'accessing' }
GtPdfwBlock >> kindName [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwBlock >> origin [
	^origin
]

{ #category : 'printing' }
GtPdfwBlock >> originSuffixAtLine: anIndex [
	^', ' , (self descriptionAtLine: anIndex)
]

{ #category : 'printing' }
GtPdfwBlock >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		space;
		nextPutAll: self summaryText
]

{ #category : 'initialization' }
GtPdfwBlock >> setOrigin: anOrigin [
	origin := anOrigin
]

{ #category : 'accessing' }
GtPdfwBlock >> shortened: aString [
	^aString size > 40
		ifTrue: [(aString first: 40) , (String with: (Character value: 16r2026))]
		ifFalse: [aString]
]

{ #category : 'accessing' }
GtPdfwBlock >> summaryText [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwBlock >> textOfRuns: aCollection [
	^String
		streamContents: [:aStream | aCollection do: [:each | aStream nextPutAll: each text]]
]

{ #category : 'copying' }
GtPdfwBlock >> withOrigin: anOrigin [
	^self copy setOrigin: anOrigin
]
