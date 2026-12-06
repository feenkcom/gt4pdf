"
I am the document outline while it is built: my items by level, written at finish as the outline dictionary and its items in pre-order.
"
Class {
	#name : 'GtPdfwOutline',
	#superclass : 'Object',
	#instVars : [
		'roots',
		'lastItems'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'building' }
GtPdfwOutline >> add: anOutlineItem [
	"WRITER.md §W5.7: an item of level n becomes the last child of the last item of level n − 1; a skipped level attaches to the last available ancestor"
	| level |
	level := anOutlineItem level.
	(self parentAtLevel: level) addChild: anOutlineItem.
	(lastItems keys select: [:each | each > level])
		do: [:each | lastItems removeKey: each].
	lastItems at: level put: anOutlineItem
]

{ #category : 'building' }
GtPdfwOutline >> addChild: anOutlineItem [
	roots add: anOutlineItem
]

{ #category : 'views' }
GtPdfwOutline >> gtOutlineFor: aView [
	<gtView>
	^GtPdfwOutlineItem
		treeOf: [self roots]
		question: 'Which outline items, at which levels, lead to which destinations?'
		on: aView
]

{ #category : 'initialization' }
GtPdfwOutline >> initialize [
	super initialize.
	roots := OrderedCollection new.
	lastItems := Dictionary new
]

{ #category : 'testing' }
GtPdfwOutline >> isEmpty [
	^roots isEmpty
]

{ #category : 'private' }
GtPdfwOutline >> item: anIndex of: aCollection [
	"A sibling before the first or after the last is absent: the item has no /Prev or /Next"
	^(anIndex between: 1 and: aCollection size)
		ifTrue: [aCollection at: anIndex]
		ifFalse: [GtPdfwNoOutlineItem new]
]

{ #category : 'accessing' }
GtPdfwOutline >> itemCount [
	^roots inject: 0 into: [:sum :each | sum + each itemCount]
]

{ #category : 'accessing' }
GtPdfwOutline >> itemsInPreOrder [
	| items |
	items := OrderedCollection new.
	roots do: [:each | each addInPreOrderTo: items].
	^items asArray
]

{ #category : 'private' }
GtPdfwOutline >> parentAtLevel: anInteger [
	anInteger - 1 to: 1
		by: -1
		do: [:each | lastItems at: each ifPresent: [:item | ^item]].
	^self
]

{ #category : 'printing' }
GtPdfwOutline >> printOn: aStream [
	aStream
		nextPutAll: 'outline of ';
		print: self itemCount;
		nextPutAll: ' items'
]

{ #category : 'accessing' }
GtPdfwOutline >> roots [
	^roots asArray
]

{ #category : 'accessing' }
GtPdfwOutline >> visibleCount [
	"WRITER.md §W5.7: the level-1 items plus the visible descendants of open items"
	^roots inject: roots size into: [:sum :each | sum + each visibleCount]
]

{ #category : 'writing' }
GtPdfwOutline >> writeItems: aCollection parent: aReference references: aDictionary on: aFileWriter [
	aCollection doWithIndex: 
			[:each :index |
			aFileWriter
				write: (each
						dictionaryWithParent: aReference
						previous: (self item: index - 1 of: aCollection)
						next: (self item: index + 1 of: aCollection)
						references: aDictionary)
				as: (aDictionary at: each)
				kind: 'OutlineItem'.
			self
				writeItems: each children
				parent: (aDictionary at: each)
				references: aDictionary
				on: aFileWriter]
]

{ #category : 'writing' }
GtPdfwOutline >> writeOn: aFileWriter [
	"WRITER.md §W4.5 item 6: reserve and write the outline dictionary, then its items in pre-order"
	| reference references |
	reference := aFileWriter reserve.
	references := IdentityDictionary new.
	self itemsInPreOrder
		do: [:each | references at: each put: aFileWriter reserve].
	aFileWriter
		write: ((GtPdfwDictionary new)
				at: 'Type' put: (GtPdfwName named: 'Outlines');
				at: 'First' put: (references at: roots first);
				at: 'Last' put: (references at: roots last);
				at: 'Count' put: (GtPdfwInteger value: self visibleCount);
				yourself)
		as: reference
		kind: 'Outlines'.
	self
		writeItems: roots
		parent: reference
		references: references
		on: aFileWriter.
	^reference
]
