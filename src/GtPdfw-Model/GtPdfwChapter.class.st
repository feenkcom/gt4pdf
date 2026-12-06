"
I am a chapter of a flow document: a title, a level, a destination name, blocks and an origin. The layout starts me on a new page with my title.
"
Class {
	#name : 'GtPdfwChapter',
	#superclass : 'Object',
	#instVars : [
		'title',
		'level',
		'destinationName',
		'blocks',
		'origin'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwChapter class >> title: aString level: anInteger destinationName: aName blocks: aCollection [
	^self
		title: aString
		level: anInteger
		destinationName: aName
		blocks: aCollection
		origin: GtPdfwNoOrigin new
]

{ #category : 'instance creation' }
GtPdfwChapter class >> title: aString level: anInteger destinationName: aName blocks: aCollection origin: anOrigin [
	^self new
		setTitle: aString
		level: anInteger
		destinationName: aName
		blocks: aCollection asArray
		origin: anOrigin
]

{ #category : 'accessing' }
GtPdfwChapter >> blocks [
	^blocks
]

{ #category : 'accessing' }
GtPdfwChapter >> destinationName [
	^destinationName
]

{ #category : 'views' }
GtPdfwChapter >> gtBlocksFor: aView [
	<gtView>
	^GtPdfwBlock
		treeOf: [blocks]
		question: 'Which blocks does this chapter hold, nested as they are laid out?'
		on: aView
]

{ #category : 'views' }
GtPdfwChapter >> gtLaidOutFor: aView [
	"Laid out alone, with the default style on A4"
	<gtView>
	^GtPdfwLaidOutPage
		listOf: 
			[GtPdfwLayout default
				pagesOfChapter: self
				firstPageIndex: 1
				firstPageNumber: 1]
		question: 'Onto which pages, and into which boxes, is this chapter laid out alone, with the default style on A4?'
		on: aView
]

{ #category : 'views' }
GtPdfwChapter >> gtOriginFor: aView [
	<gtView>
	^(aView forward)
		title: 'Origin';
		question: 'From which page does this chapter come?';
		priority: 30;
		object: [origin];
		view: #gtChainFor:
]

{ #category : 'accessing' }
GtPdfwChapter >> level [
	^level
]

{ #category : 'accessing' }
GtPdfwChapter >> origin [
	^origin
]

{ #category : 'printing' }
GtPdfwChapter >> printOn: aStream [
	aStream
		nextPutAll: 'chapter ';
		nextPutAll: (GtPdfwDescriptionText quoted: title);
		nextPutAll: ' level ';
		print: level;
		nextPutAll: ', ';
		print: blocks size;
		nextPutAll: ' blocks'
]

{ #category : 'initialization' }
GtPdfwChapter >> setTitle: aString level: anInteger destinationName: aName blocks: anArray origin: anOrigin [
	title := aString.
	level := anInteger.
	destinationName := aName.
	blocks := anArray.
	origin := anOrigin
]

{ #category : 'accessing' }
GtPdfwChapter >> title [
	^title
]
