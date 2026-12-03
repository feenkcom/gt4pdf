"
I am the content diff of a page in documents A and B. I split the operations of each page into top-level GtPdfiDiffBlock objects and pair them: blocks matched by GtPdfiMyers on their keys are the same, the remaining ones are moved (same key), changed (same first operator), deleted or inserted. I group the differing operations into change categories and draw them, with the moved blocks and the pixel cells, as overlay layers.
"
Class {
	#name : 'GtPdfiContentDiff',
	#superclass : 'Object',
	#instVars : [
		'pageA',
		'pageB',
		'pixelDiff',
		'blocksA',
		'blocksB',
		'blockChanges'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiContentDiff class >> pageA: aPage pageB: anotherPage pixelDiff: aPixelDiff [
	^self new setPageA: aPage pageB: anotherPage pixelDiff: aPixelDiff
]

{ #category : 'initialization' }
GtPdfiContentDiff >> addChangedBlocksOf: deleted and: inserted from: someBlocks to: otherBlocks into: aDictionary [
	"INSTRUCTIONS §8.4.3: each remaining deleted block takes the first remaining inserted block with the same first operator"
	deleted copy do: 
			[:each |
			inserted
				detect: 
					[:other |
					(otherBlocks at: other) firstOperatorName
						= (someBlocks at: each) firstOperatorName]
				ifFound: 
					[:other |
					aDictionary at: each
						put: (GtPdfiChangedBlock from: (someBlocks at: each)
								to: (otherBlocks at: other)).
					deleted remove: each.
					inserted remove: other]
				ifNone: []]
]

{ #category : 'initialization' }
GtPdfiContentDiff >> addMovedBlocksOf: deleted and: inserted from: someBlocks to: otherBlocks into: aDictionary [
	"INSTRUCTIONS §8.4.3: each deleted block, in order, takes the first unused inserted block with the same key"
	deleted copy do: 
			[:each |
			inserted
				detect: [:other | (otherBlocks at: other) key = (someBlocks at: each) key]
				ifFound: 
					[:other |
					aDictionary at: each
						put: (GtPdfiMovedBlock from: (someBlocks at: each)
								to: (otherBlocks at: other)).
					deleted remove: each.
					inserted remove: other]
				ifNone: []]
]

{ #category : 'accessing' }
GtPdfiContentDiff >> blockChanges [
	^blockChanges
]

{ #category : 'initialization' }
GtPdfiContentDiff >> blockChangesFrom: someBlocks to: otherBlocks [
	"INSTRUCTIONS §8.4.3: Myers on the block keys, then moved blocks, then changed blocks; the rest are deleted or inserted"
	| pairs changesOfA deleted inserted |
	pairs := (GtPdfiMyers from: (someBlocks collect: [:each | each key])
				to: (otherBlocks collect: [:each | each key])) matchedPairs.
	changesOfA := Dictionary new.
	pairs do: 
			[:each |
			changesOfA at: each key
				put: (GtPdfiSameBlock from: (someBlocks at: each key)
						to: (otherBlocks at: each value))].
	deleted := ((1 to: someBlocks size)
				reject: [:each | changesOfA includesKey: each]) asOrderedCollection.
	inserted := ((1 to: otherBlocks size)
				copyWithoutAll: (pairs collect: [:each | each value])) asOrderedCollection.
	self
		addMovedBlocksOf: deleted
		and: inserted
		from: someBlocks
		to: otherBlocks
		into: changesOfA.
	self
		addChangedBlocksOf: deleted
		and: inserted
		from: someBlocks
		to: otherBlocks
		into: changesOfA.
	deleted do: 
			[:each |
			changesOfA at: each put: (GtPdfiDeletedBlock block: (someBlocks at: each))].
	^((1 to: someBlocks size) collect: [:each | changesOfA at: each]) asArray
		, (inserted
				collect: [:each | GtPdfiInsertedBlock block: (otherBlocks at: each)])
					asArray
]

{ #category : 'accessing' }
GtPdfiContentDiff >> blocksA [
	^blocksA
]

{ #category : 'accessing' }
GtPdfiContentDiff >> blocksB [
	^blocksB
]

{ #category : 'printing' }
GtPdfiContentDiff >> categoriesDescription [
	^', ' join: (self changeCategories collect: [:each | each printString])
]

{ #category : 'views' }
GtPdfiContentDiff >> categoryLayers [
	^self changeCategories
		withIndexCollect: [:each :index | each layerColored: (GtPdfiOverlayLayer colorAt: index)]
]

{ #category : 'diff' }
GtPdfiContentDiff >> changeCategories [
	"INSTRUCTIONS §14.6: the differing operations grouped by category name, in diff order within each category"
	| categories |
	categories := (self differingOperations
				groupedBy: [:each | each categoryName]) associations
				collect: 
					[:each |
					GtPdfiChangeCategory
						name: each key
						changes: each value
						diff: self].
	^(categories asSortedCollection: [:a :b | a precedes: b]) asArray
]

{ #category : 'collecting' }
GtPdfiContentDiff >> changedOperations [
	^blockChanges flatCollect: [:each | each changedOperations]
]

{ #category : 'printing' }
GtPdfiContentDiff >> changesDescription [
	| counts |
	counts := ((Array
				with: self changedOperations size -> 'changed'
				with: self deletedOperations size -> 'deleted'
				with: self insertedOperations size -> 'inserted'
				with: self movedBlocks size -> (self movedBlocks size = 1
								ifTrue: ['moved block']
								ifFalse: ['moved blocks']))
					reject: [:each | each key = 0])
					collect: [:each | each key printString , ' ' , each value].
	^counts isEmpty ifTrue: ['no change'] ifFalse: [', ' join: counts]
]

{ #category : 'collecting' }
GtPdfiContentDiff >> deletedOperations [
	"INSTRUCTIONS §8.4.3: deleted operations of changed blocks and all operations of deleted blocks, none of moved blocks"
	^blockChanges flatCollect: [:each | each deletedOperations]
]

{ #category : 'collecting' }
GtPdfiContentDiff >> differingOperations [
	^blockChanges flatCollect: [:each | each differingOperations]
]

{ #category : 'views' }
GtPdfiContentDiff >> gtBlockChangesFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		blockChanges: [blockChanges]
		on: aView
		title: 'Block changes'
		priority: 20)
		question: 'How were the top-level blocks of the page matched between A and B?';
		yourself
]

{ #category : 'views' }
GtPdfiContentDiff >> gtChangeCategoriesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Change categories';
		question: 'Which categories of change does this page have, and how many changes are in each?';
		priority: 25;
		items: [self changeCategories];
		column: 'Category'
			text: [:each | each name]
			width: 200;
		column: 'Changes' text: [:each | each size printString]
]

{ #category : 'views' }
GtPdfiContentDiff >> gtOperationChangesFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		operationChanges: [self differingOperations]
		on: aView
		title: 'Operation changes'
		priority: 30)
		question: 'Which operations differ between page A and page B?';
		yourself
]

{ #category : 'views' }
GtPdfiContentDiff >> gtOperationsSideBySideFor: aView [
	<gtView>
	^(self operationsPicture withActions: aView explicit)
		title: 'Side by side (operations)';
		question: 'Where on the two pages does each change category take effect?';
		priority: 11;
		stencil: [self operationsPicture element]
]

{ #category : 'views' }
GtPdfiContentDiff >> gtPixelCellsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Pixel cells';
		question: 'Which pixel cells differ between the rasters of the two pages?';
		priority: 40;
		object: [pixelDiff];
		view: #gtPixelCellsFor:
]

{ #category : 'views' }
GtPdfiContentDiff >> gtSideBySideFor: aView [
	<gtView>
	^(self picture withActions: aView explicit)
		title: 'Side by side';
		question: 'Where on the two pages are the differing operations, the moved blocks and the differing pixels?';
		priority: 10;
		stencil: [self picture element]
]

{ #category : 'collecting' }
GtPdfiContentDiff >> insertedOperations [
	^blockChanges flatCollect: [:each | each insertedOperations]
]

{ #category : 'views' }
GtPdfiContentDiff >> movedBlockLayers [
	| moved |
	moved := self movedBlocks.
	^moved isEmpty
		ifTrue: [#()]
		ifFalse: 
			[Array with: (GtPdfiOverlayLayer
						label: 'moved blocks ' , moved size printString
						color: Color blue
						areasInA: (moved collect: [:each | each areaInA])
						areasInB: (moved collect: [:each | each areaInB]))]
]

{ #category : 'collecting' }
GtPdfiContentDiff >> movedBlocks [
	^blockChanges flatCollect: [:each | each movedBlocks]
]

{ #category : 'views' }
GtPdfiContentDiff >> operationLayers [
	"Every differing operation (on its effect area) and every moved block as one layer"
	| differing moved |
	differing := self differingOperations.
	moved := self movedBlocks.
	^(differing isEmpty and: [moved isEmpty])
		ifTrue: [#()]
		ifFalse: 
			[Array with: (GtPdfiOverlayLayer
						label: 'operations '
								, (moved inject: differing size
										into: [:sum :each | sum + each operationChanges size]) printString
						color: Color orange
						areasInA: (differing collect: [:each | each effectAreaInA])
								, (moved collect: [:each | each areaInA])
						areasInB: (differing collect: [:each | each effectAreaInB])
								, (moved collect: [:each | each areaInB]))]
]

{ #category : 'accessing' }
GtPdfiContentDiff >> operationsA [
	^pageA operations
]

{ #category : 'accessing' }
GtPdfiContentDiff >> operationsB [
	^pageB operations
]

{ #category : 'printing' }
GtPdfiContentDiff >> operationsDescription [
	^self operationsA size printString , ' -> '
		, self operationsB size printString
]

{ #category : 'views' }
GtPdfiContentDiff >> operationsPicture [
	^GtPdfiFitDiffPicture
		pageA: pageA
		pageB: pageB
		layers: self categoryLayers , self movedBlockLayers
				, (pixelDiff pixelLayers collect: [:each | each hidden])
]

{ #category : 'accessing' }
GtPdfiContentDiff >> pageA [
	^pageA
]

{ #category : 'accessing' }
GtPdfiContentDiff >> pageB [
	^pageB
]

{ #category : 'views' }
GtPdfiContentDiff >> picture [
	^GtPdfiFitDiffPicture
		pageA: pageA
		pageB: pageB
		layers: self operationLayers , pixelDiff pixelLayers
]

{ #category : 'accessing' }
GtPdfiContentDiff >> pixelDiff [
	^pixelDiff
]

{ #category : 'printing' }
GtPdfiContentDiff >> printOn: aStream [
	aStream
		nextPutAll: 'content diff of page ';
		print: pageA number;
		nextPutAll: ': ';
		nextPutAll: self summaryDescription
]

{ #category : 'initialization' }
GtPdfiContentDiff >> setPageA: aPage pageB: anotherPage pixelDiff: aPixelDiff [
	pageA := aPage.
	pageB := anotherPage.
	pixelDiff := aPixelDiff.
	blocksA := GtPdfiDiffBlock blocksOf: aPage operations.
	blocksB := GtPdfiDiffBlock blocksOf: anotherPage operations.
	blockChanges := self blockChangesFrom: blocksA to: blocksB
]

{ #category : 'printing' }
GtPdfiContentDiff >> summaryDescription [
	| kinds |
	kinds := (blockChanges collect: [:each | each kindName]) asBag.
	^blocksA size printString , ' -> ' , blocksB size printString
		, ' blocks: '
			, (', ' join: (kinds asSet asSortedCollection asArray
							collect: [:each | (kinds occurrencesOf: each) printString , ' ' , each]))
]

{ #category : 'printing' }
GtPdfiContentDiff >> textChangesDescription [
	| descriptions |
	descriptions := self changedOperations
				flatCollect: [:each | each textChangeDescriptions].
	^descriptions size > 3
		ifTrue: 
			[('; ' join: (descriptions first: 3)) , '; … ('
				, descriptions size printString , ')']
		ifFalse: ['; ' join: descriptions]
]
