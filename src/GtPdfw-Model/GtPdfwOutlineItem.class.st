"
I am an item of the document outline: a title, a destination name, a level and my children.
"
Class {
	#name : 'GtPdfwOutlineItem',
	#superclass : 'Object',
	#instVars : [
		'title',
		'destinationName',
		'level',
		'children'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwOutlineItem class >> title: aString level: anInteger destination: aName [
	^self new setTitle: aString level: anInteger destinationName: aName
]

{ #category : 'views' }
GtPdfwOutlineItem class >> treeOf: aBlock question: aString on: aView [
	^(aView columnedTree)
		title: 'Outline';
		question: aString;
		priority: 10;
		items: aBlock;
		children: [:each | each children];
		expandAll;
		column: 'Title' text: [:each | each title];
		column: 'Level'
			text: [:each | each level]
			width: 50;
		column: 'Destination'
			text: [:each | GtPdfwDescriptionText quoted: each destinationName]
			width: 160;
		column: 'Shown'
			text: [:each | each isOpen ifTrue: ['open'] ifFalse: ['closed']]
			width: 60
]

{ #category : 'building' }
GtPdfwOutlineItem >> addChild: anOutlineItem [
	children add: anOutlineItem
]

{ #category : 'accessing' }
GtPdfwOutlineItem >> addInPreOrderTo: aCollection [
	aCollection add: self.
	children do: [:each | each addInPreOrderTo: aCollection]
]

{ #category : 'writing' }
GtPdfwOutlineItem >> addReferenceAt: aKey to: aDictionary references: aReferenceDictionary [
	aDictionary at: aKey put: (aReferenceDictionary at: self)
]

{ #category : 'accessing' }
GtPdfwOutlineItem >> children [
	^children asArray
]

{ #category : 'accessing' }
GtPdfwOutlineItem >> destinationName [
	^destinationName
]

{ #category : 'writing' }
GtPdfwOutlineItem >> dictionaryWithParent: aParentReference previous: aPreviousItem next: aNextItem references: aDictionary [
	"WRITER.md §W5.7: /Title /Parent /Prev /Next /First /Last /Count /Dest, keys absent when they do not apply"
	| dictionary |
	dictionary := GtPdfwDictionary new.
	dictionary
		at: 'Title' put: (GtPdfwLiteralString textString: title);
		at: 'Parent' put: aParentReference.
	aPreviousItem addReferenceAt: 'Prev' to: dictionary references: aDictionary.
	aNextItem addReferenceAt: 'Next' to: dictionary references: aDictionary.
	children isEmpty
		ifFalse: 
			[dictionary
				at: 'First' put: (aDictionary at: children first);
				at: 'Last' put: (aDictionary at: children last);
				at: 'Count'
					put: (GtPdfwInteger value: (self isOpen
									ifTrue: [self visibleCount]
									ifFalse: [children size negated]))].
	dictionary at: 'Dest'
		put: (GtPdfwLiteralString destinationName: destinationName).
	^dictionary
]

{ #category : 'views' }
GtPdfwOutlineItem >> gtOutlineFor: aView [
	<gtView>
	^GtPdfwOutlineItem
		treeOf: [{self}]
		question: 'Which destination does this outline item lead to, and which items, at which levels, are below it?'
		on: aView
]

{ #category : 'testing' }
GtPdfwOutlineItem >> isOpen [
	"WRITER.md §W5.7: level-1 items are open, all others closed"
	^level = 1
]

{ #category : 'accessing' }
GtPdfwOutlineItem >> itemCount [
	^children inject: 1 into: [:sum :each | sum + each itemCount]
]

{ #category : 'accessing' }
GtPdfwOutlineItem >> level [
	^level
]

{ #category : 'printing' }
GtPdfwOutlineItem >> printOn: aStream [
	aStream
		nextPutAll: 'outline ';
		print: level;
		space;
		nextPutAll: (GtPdfwDescriptionText quoted: title);
		nextPutAll: ' to ';
		nextPutAll: (GtPdfwDescriptionText quoted: destinationName)
]

{ #category : 'initialization' }
GtPdfwOutlineItem >> setTitle: aString level: anInteger destinationName: aName [
	title := aString.
	level := anInteger.
	destinationName := aName.
	children := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwOutlineItem >> title [
	^title
]

{ #category : 'accessing' }
GtPdfwOutlineItem >> visibleCount [
	"WRITER.md §W5.7: an open item shows its children; in this version they are closed"
	^self isOpen ifTrue: [children size] ifFalse: [0]
]
