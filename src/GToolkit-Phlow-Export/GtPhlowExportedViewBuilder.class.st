"
I build the exported view of a Phlow view with my strategy, reading the items and texts through the data sources of Remote Phlow, as far as my limits allow.
"
Class {
	#name : 'GtPhlowExportedViewBuilder',
	#superclass : 'Object',
	#instVars : [
		'strategy',
		'limits'
	],
	#category : 'GToolkit-Phlow-Export',
	#package : 'GToolkit-Phlow-Export'
}

{ #category : 'instance creation' }
GtPhlowExportedViewBuilder class >> strategy: anExportStrategy [
	^self strategy: anExportStrategy limits: GtPhlowExportLimits new
]

{ #category : 'instance creation' }
GtPhlowExportedViewBuilder class >> strategy: anExportStrategy limits: anExportLimits [
	^self new setStrategy: anExportStrategy limits: anExportLimits
]

{ #category : 'private' }
GtPhlowExportedViewBuilder >> columnTitlesOf: aView [
	^aView columns asArray collect: [:each | each title asString]
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> columnedTreeOf: aView [
	^aView canBeGtDeclarativeView
		ifTrue: 
			[self fill: (GtPhlowExportedColumnedTree
						columnTitles: (self columnTitlesOf: aView))
				from: aView]
		ifFalse: [self pictureOfElementsIn: aView]
]

{ #category : 'private' }
GtPhlowExportedViewBuilder >> dataSourceOf: aView [
	"The data source of Remote Phlow computes the items and their text as a remote GT shows them"
	^aView asGtDeclarativeView phlowDataSource
]

{ #category : 'exporting' }
GtPhlowExportedViewBuilder >> exportedViewOf: aView [
	"A view that fails while it is read is shown as a picture, which shows the error as GT does"
	^[strategy exportedViewOf: aView builder: self] on: Error
		do: [:anError | self failureOf: aView error: anError]
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> failureOf: aView error: anError [
	^GtPhlowExportedFailure view: aView reason: 'error: ' , anError description
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> fill: anExportedTree from: aView [
	"Level by level, so that a limit keeps the upper levels; nodes the view expands stay expanded"
	| dataSource level depth nodeCount |
	dataSource := self dataSourceOf: aView.
	level := (self nodesOf: dataSource)
				collect: [:each | each -> (self treeNodeOf: each)].
	level do: [:each | anExportedTree addRoot: each value].
	nodeCount := level size.
	dataSource retrieveTotalItemsCount > level size
		ifTrue: [anExportedTree beTruncated].
	depth := 1.
	[level isEmpty] whileFalse: 
			[| nextLevel |
			nextLevel := OrderedCollection new.
			level do: 
					[:each |
					| children shown |
					children := dataSource buildChildrenForNode: each key atPath: #().
					shown := depth < limits maximumDepth
								ifTrue: [children first: (children size min: limits maximumNodes - nodeCount)]
								ifFalse: [#()].
					shown size < children size ifTrue: [anExportedTree beTruncated].
					nodeCount := nodeCount + shown size.
					shown do: 
							[:child |
							| node |
							node := self treeNodeOf: child.
							each value addChild: node.
							nextLevel add: child -> node]].
			level := nextLevel.
			depth := depth + 1].
	^anExportedTree
]

{ #category : 'limits' }
GtPhlowExportedViewBuilder >> limits [
	^limits
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> listOf: aView [
	^aView canBeGtDeclarativeView
		ifTrue: 
			[| dataSource |
			dataSource := self dataSourceOf: aView.
			GtPhlowExportedList cells: ((self nodesOf: dataSource)
						collect: [:each | each nodeValue exportedCell])
				totalCount: dataSource retrieveTotalItemsCount]
		ifFalse: [self pictureOfElementsIn: aView]
]

{ #category : 'private' }
GtPhlowExportedViewBuilder >> nodesOf: aDataSource [
	| nodes |
	nodes := OrderedCollection new.
	aDataSource
		forNodesFrom: 1
		to: limits maximumRows
		withIndexDo: [:each | nodes add: each].
	^nodes asArray
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> pictureOf: aView reason: aString [
	^GtPhlowExportedPicture view: aView reason: aString
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> pictureOfElementsIn: aView [
	^self pictureOf: aView reason: 'its items are elements, not text'
]

{ #category : 'initialization' }
GtPhlowExportedViewBuilder >> setStrategy: anExportStrategy limits: anExportLimits [
	strategy := anExportStrategy.
	limits := anExportLimits
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> tableOf: aView [
	"Every column of a declarative view is text, so its table has only text cells"
	^aView canBeGtDeclarativeView
		ifTrue: [self tableWithPicturesOf: aView]
		ifFalse: [self pictureOfElementsIn: aView]
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> tableWithPicturesOf: aView [
	"A column whose cells are text gives text cells, any other column picture cells"
	| dataSource titles |
	dataSource := self dataSourceOf: aView.
	titles := self columnTitlesOf: aView.
	^GtPhlowExportedTable
		columnTitles: titles
		rows: ((self nodesOf: dataSource) withIndexCollect: 
					[:node :rowIndex |
					GtPhlowExportedRow columnTitles: titles
						cells: (aView columns asArray withIndexCollect: 
									[:column :columnIndex |
									column canBeForGtDeclarativeView
										ifTrue: [(node nodeValue columnValues at: columnIndex) exportedCell]
										ifFalse: 
											[GtPhlowExportedPictureCell
												column: column
												rowObject: node targetObject
												rowIndex: rowIndex
												columnIndex: columnIndex]])])
		totalCount: dataSource retrieveTotalItemsCount
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> textOf: aView [
	| string |
	string := (self dataSourceOf: aView) computeText string.
	^GtPhlowExportedText
		string: (string first: (string size min: limits maximumTextSize))
		totalSize: string size
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> treeNodeOf: aDataNode [
	"A node the view expands has its children already: it is shown open"
	^GtPhlowExportedTreeNode cells: aDataNode nodeValue exportedCells
		isExpanded: aDataNode hasChildNodesData
]

{ #category : 'building' }
GtPhlowExportedViewBuilder >> treeOf: aView [
	^self fill: GtPhlowExportedTree new from: aView
]
