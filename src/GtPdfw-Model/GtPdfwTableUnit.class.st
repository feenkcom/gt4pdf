"
I place a table row by row, repeating its header row on each page and stroking its cell edges after each part.
"
Class {
	#name : 'GtPdfwTableUnit',
	#superclass : 'GtPdfwFlowUnit',
	#instVars : [
		'headerRows',
		'rows',
		'columnCount'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTableUnit class >> block: aBlock context: aFlowContext spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter headerRows: aHeaderCollection rows: aRowCollection columnCount: anInteger [
	"A row is an array of cells, a cell the array of its lines"
	^(self
		block: aBlock
		context: aFlowContext
		spaceBefore: aSpaceBefore
		spaceAfter: aSpaceAfter)
			setHeaderRows: aHeaderCollection asArray
			rows: aRowCollection asArray
			columnCount: anInteger
]

{ #category : 'placing' }
GtPdfwTableUnit >> addOverfullProblemOfRow: aNumber in: aLayout [
	"WRITER.md §W8.4: a row that does not fit in a frame is placed alone and overflows"
	| summary |
	summary := (self originOfLine: aNumber) summary.
	aLayout addProblem: (GtPdfwOverfullBox subject: summary description
				originSummary: summary)
]

{ #category : 'placing' }
GtPdfwTableUnit >> addRulesAt: aCollection in: aLayout [
	"WRITER.md §W8.4: every cell edge stroked 0.5 wide, gray 0.6, centred on the edge, after the part's cell texts"
	| pageHeight top bottom columnWidth origin commands |
	pageHeight := aLayout pageHeight.
	top := aCollection first.
	bottom := aCollection last.
	columnWidth := self width / columnCount.
	origin := self originOfLine: 0.
	commands := OrderedCollection new.
	aCollection do: 
			[:each |
			commands add: (self
						ruleFrom: self left @ (pageHeight - each)
						to: (self left + self width) @ (pageHeight - each)
						in: aLayout
						origin: origin)].
	0 to: columnCount
		do: 
			[:each |
			| x |
			x := self left + (each * columnWidth).
			commands add: (self
						ruleFrom: x @ (pageHeight - top)
						to: x @ (pageHeight - bottom)
						in: aLayout
						origin: origin)].
	aLayout
		addBox: (GtPdfwLayoutBox
				block: block
				lineIndex: 0
				rectangle: (aLayout
						rectangleLeft: self left
						top: top
						width: self width
						height: bottom - top)
				commands: commands)
		top: top
		bottom: bottom
		for: self
]

{ #category : 'accessing' }
GtPdfwTableUnit >> heightOfHeaderIn: aLayout [
	^headerRows inject: 0
		into: [:sum :each | sum + (self heightOfRow: each in: aLayout)]
]

{ #category : 'accessing' }
GtPdfwTableUnit >> heightOfRow: aRow in: aLayout [
	"WRITER.md §W8.4: a row is as tall as its tallest cell, lines × 12 + 6"
	^(aRow inject: 0 into: [:max :each | max max: each size])
		* aLayout style tableLineHeight + (2 * aLayout style tableCellPadding)
]

{ #category : 'placing' }
GtPdfwTableUnit >> placeHeaderOfPartFrom: anIndex edges: aCollection in: aLayout [
	"WRITER.md §W8.4: the header rows on top of every part, the markers with the first part; a header taller than the frame overflows, reported once"
	headerRows withIndexDo: 
			[:each :number |
			aCollection add: (self
						placeRow: each
						number: number
						top: aCollection last
						withMarkers: (anIndex = 1 and: [number = 1])
						in: aLayout)].
	(anIndex = 1 and: [(self heightOfHeaderIn: aLayout) > aLayout frameHeight])
		ifTrue: [self addOverfullProblemOfRow: 1 in: aLayout]
]

{ #category : 'placing' }
GtPdfwTableUnit >> placeIn: aLayout at: anIndex [
	"WRITER.md §W8.4: a table splits between rows; each part holds the header row and at least one row"
	| next |
	aLayout beginUnit: self.
	next := 1.
	
	[aLayout newPageUnlessFits: (self startOfPartAt: next in: aLayout).
	next := self placePartFrom: next in: aLayout.
	next <= rows size]
			whileTrue: [aLayout newPage].
	aLayout endUnit: self
]

{ #category : 'placing' }
GtPdfwTableUnit >> placePartFrom: anIndex in: aLayout [
	"Answers the index of the first row not placed"
	| edges next |
	edges := OrderedCollection with: aLayout top.
	self placeHeaderOfPartFrom: anIndex edges: edges in: aLayout.
	next := self placeRowsFrom: anIndex edges: edges in: aLayout.
	self addRulesAt: edges in: aLayout.
	aLayout advanceTo: edges last.
	^next
]

{ #category : 'placing' }
GtPdfwTableUnit >> placeRow: aRow number: aNumber top: aTop withMarkers: aBoolean in: aLayout [
	"WRITER.md §W8.4: cell text left- and top-aligned inside a padding of 3; answers the row's bottom"
	| style height origin commands columnWidth |
	style := aLayout style.
	height := self heightOfRow: aRow in: aLayout.
	origin := self originOfLine: aNumber.
	commands := OrderedCollection new.
	aBoolean
		ifTrue: 
			[self
				addBodyMarkersTo: commands
				top: aTop
				layout: aLayout
				origin: origin].
	columnWidth := self width / columnCount.
	aRow withIndexDo: 
			[:cell :column |
			cell withIndexDo: 
					[:line :position |
					line
						addCommandsTo: commands
						left: self left + ((column - 1) * columnWidth) + style tableCellPadding
						top: aTop + style tableCellPadding
								+ ((position - 1) * style tableLineHeight)
						height: style tableLineHeight
						pageHeight: aLayout pageHeight
						origin: origin]].
	aLayout
		addBox: (GtPdfwLayoutBox
				block: block
				lineIndex: aNumber
				rectangle: (aLayout
						rectangleLeft: self left
						top: aTop
						width: self width
						height: height)
				commands: commands)
		top: aTop
		bottom: aTop + height
		for: self.
	^aTop + height
]

{ #category : 'placing' }
GtPdfwTableUnit >> placeRowsFrom: anIndex edges: aCollection in: aLayout [
	"WRITER.md §W8.4, §W1 (no silent loss): at least one row, then the rows that fit; a row that does not fit in the frame (taller than it, or below a header taller than it) overflows with a problem. Answers the index of the first row not placed"
	| next |
	next := anIndex.
	
	[next <= rows size and: 
			[next = anIndex or: 
					[self
						row: next
						fitsBelow: aCollection last
						in: aLayout]]]
			whileTrue: 
				[aCollection add: (self
							placeRow: (rows at: next)
							number: headerRows size + next
							top: aCollection last
							withMarkers: (next = 1 and: [headerRows isEmpty])
							in: aLayout).
				aCollection last > aLayout frameBottom
					ifTrue: [self addOverfullProblemOfRow: headerRows size + next in: aLayout].
				next := next + 1].
	^next
]

{ #category : 'placing' }
GtPdfwTableUnit >> row: anIndex fitsBelow: aTop in: aLayout [
	^aTop + (self heightOfRow: (rows at: anIndex) in: aLayout)
		<= aLayout frameBottom
]

{ #category : 'placing' }
GtPdfwTableUnit >> ruleFrom: aPoint to: anotherPoint in: aLayout origin: anOrigin [
	^(GtPdfwStrokeCommand
		path: (GtPdfwPath build: 
					[:path |
					path
						moveTo: aPoint;
						lineTo: anotherPoint])
		color: aLayout style tableRuleColor
		style: (GtPdfwStrokeStyle default withWidth: aLayout style tableRuleWidth))
			withOrigin: anOrigin
]

{ #category : 'initialization' }
GtPdfwTableUnit >> setHeaderRows: aHeaderArray rows: aRowArray columnCount: anInteger [
	headerRows := aHeaderArray.
	rows := aRowArray.
	columnCount := anInteger
]

{ #category : 'placing' }
GtPdfwTableUnit >> startHeightIn: aLayout at: anIndex [
	^self startOfPartAt: 1 in: aLayout
]

{ #category : 'placing' }
GtPdfwTableUnit >> startOfPartAt: anIndex in: aLayout [
	"WRITER.md §W8.4: the header row and the first row of the part"
	^(self heightOfHeaderIn: aLayout) + (anIndex <= rows size
				ifTrue: [self heightOfRow: (rows at: anIndex) in: aLayout]
				ifFalse: [0])
]
