"
I lay out the blocks of one chapter into laid-out pages (GtPdfwLaidOutPage) by the rules of WRITER.md §W8.3 and §W8.4: I turn the blocks into units, then place them top to bottom in the frames of the template.
"
Class {
	#name : 'GtPdfwLayout',
	#superclass : 'Object',
	#instVars : [
		'style',
		'template',
		'problems',
		'units',
		'pages',
		'boxes',
		'cursor',
		'gap',
		'isAtTop',
		'pendingSpace',
		'pendingAnchors',
		'quoteExtents',
		'headingCount',
		'chapterTitle',
		'chapterLevel',
		'chapterDestination',
		'pageIndex',
		'pageNumber',
		'isChapterStart'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLayout class >> default [
	^self
		style: GtPdfwStyle default
		template: GtPdfwPageTemplate a4
		problems: GtPdfwProblemList new
]

{ #category : 'instance creation' }
GtPdfwLayout class >> style: aStyle template: aPageTemplate problems: aProblemList [
	^self new setStyle: aStyle template: aPageTemplate problems: aProblemList
]

{ #category : 'units' }
GtPdfwLayout >> addAnchor: anAnchorBlock context: aFlowContext [
	units add: (GtPdfwAnchorUnit
				block: anAnchorBlock
				context: aFlowContext
				spaceBefore: 0
				spaceAfter: 0)
]

{ #category : 'units' }
GtPdfwLayout >> addBlocks: aCollection context: aFlowContext [
	aCollection do: [:each | each addUnitsTo: self context: aFlowContext]
]

{ #category : 'placing' }
GtPdfwLayout >> addBox: aLayoutBox top: aTop bottom: aBottom for: aUnit [
	self resolveAnchorsAt: aTop.
	boxes add: aLayoutBox.
	aUnit context quoteBars
		do: [:each | self extend: each top: aTop bottom: aBottom].
	isAtTop := false
]

{ #category : 'units' }
GtPdfwLayout >> addCode: aFlowBlock context: aFlowContext [
	"WRITER.md §W8.1: the text width is the available width minus the padding on both sides"
	| width lines |
	width := aFlowContext width - (2 * style codePadding).
	lines := aFlowBlock lines flatCollect: 
					[:each |
					(GtPdfwLineBreaker runs: each tabWidth: style codeTabWidth)
						codeLinesAt: width
						continuationSpaces: style codeContinuationSpaces].
	lines isEmpty ifTrue: [^self].
	units add: (GtPdfwCodeUnit
				block: aFlowBlock
				context: aFlowContext
				spaceBefore: style codeSpaceBefore
				spaceAfter: style codeSpaceAfter
				lines: lines asArray)
]

{ #category : 'units' }
GtPdfwLayout >> addFigure: aFigureBlock context: aFlowContext [
	"WRITER.md §W8.4: scaled down, never up, to the available width and 0.6 of the frame height, keeping its aspect ratio"
	| natural scale |
	natural := aFigureBlock naturalSize.
	scale := self scaleOfFigureSize: natural in: aFlowContext.
	units add: (GtPdfwFigureUnit
				block: aFigureBlock
				context: aFlowContext
				spaceBefore: style figureSpaceBefore
				spaceAfter: style figureSpaceAfter
				size: (natural x * scale) @ (natural y * scale)
				captionLines: (self linesOfRuns: aFigureBlock caption
						width: aFlowContext width))
]

{ #category : 'units' }
GtPdfwLayout >> addHeading: aFlowBlock context: aFlowContext [
	self
		addHeading: aFlowBlock
		context: aFlowContext
		unitClass: GtPdfwHeadingUnit
]

{ #category : 'units' }
GtPdfwLayout >> addHeading: aFlowBlock context: aFlowContext unitClass: aUnitClass [
	self
		addHeading: aFlowBlock
		lines: (self linesOfRuns: aFlowBlock runs width: aFlowContext width)
		context: aFlowContext
		unitClass: aUnitClass
]

{ #category : 'units' }
GtPdfwLayout >> addHeading: aFlowBlock lines: aCollectionOfLines context: aFlowContext unitClass: aUnitClass [
	| level |
	level := aFlowBlock level.
	self
		addLines: aCollectionOfLines
		of: aFlowBlock
		context: aFlowContext
		unitClass: aUnitClass
		lineHeight: (style headingLineHeightOfLevel: level)
		spaceBefore: (style headingSpaceBeforeOfLevel: level)
		spaceAfter: (style headingSpaceAfterOfLevel: level)
]

{ #category : 'units' }
GtPdfwLayout >> addIndent: anIndentBlock context: aFlowContext [
	self addBlocks: anIndentBlock blocks
		context: (aFlowContext nestedBy: style nestingIndent
				maximum: style nestingMaximumLevels)
]

{ #category : 'units' }
GtPdfwLayout >> addLines: aCollection of: aFlowBlock context: aFlowContext unitClass: aUnitClass lineHeight: aLineHeight spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter [
	"WRITER.md §W8.3: a paragraph without text takes no space"
	aCollection isEmpty ifTrue: [^self].
	units add: (aUnitClass
				block: aFlowBlock
				context: aFlowContext
				spaceBefore: aSpaceBefore
				spaceAfter: aSpaceAfter
				lines: aCollection
				lineHeight: aLineHeight)
]

{ #category : 'units' }
GtPdfwLayout >> addList: aListBlock context: aFlowContext [
	"WRITER.md §W8.4: a list is a container; its marker is drawn with the first line of its item, so it goes to the item's first unit that draws (not an anchor or a page break)"
	| first itemContext |
	first := units size + 1.
	itemContext := aFlowContext indentedBy: style listIndent.
	aListBlock items withIndexDo: 
			[:item :index |
			| itemFirst |
			itemFirst := units size + 1.
			item addUnitsTo: self context: itemContext.
			(itemFirst to: units size)
				detect: [:each | (units at: each) drawsMarkers]
				ifFound: 
					[:each |
					(units at: each) addMarker: (GtPdfwListMarker
								text: (aListBlock kind markerAt: index style: style)
								right: itemContext left - style listMarkerGap)]
				ifNone: []].
	self
		widenUnitsFrom: first
		before: style listSpaceBefore
		after: style listSpaceAfter
]

{ #category : 'units' }
GtPdfwLayout >> addPageBreak: aPageBreakBlock context: aFlowContext [
	units add: (GtPdfwPageBreakUnit
				block: aPageBreakBlock
				context: aFlowContext
				spaceBefore: 0
				spaceAfter: 0)
]

{ #category : 'units' }
GtPdfwLayout >> addParagraph: aFlowBlock context: aFlowContext [
	self
		addLines: (aFlowBlock linesAt: aFlowContext width)
		of: aFlowBlock
		context: aFlowContext
		unitClass: GtPdfwLinesUnit
		lineHeight: style bodyLineHeight
		spaceBefore: style bodySpaceBefore
		spaceAfter: style bodySpaceAfter
]

{ #category : 'placing' }
GtPdfwLayout >> addPendingAnchor: anAnchorUnit [
	pendingAnchors add: anAnchorUnit
]

{ #category : 'units' }
GtPdfwLayout >> addPlaceholder: aPlaceholderBlock context: aFlowContext [
	units add: (GtPdfwPlaceholderUnit
				block: aPlaceholderBlock
				context: aFlowContext
				spaceBefore: style placeholderSpaceBefore
				spaceAfter: style placeholderSpaceAfter
				lines: (self linesOfRuns: aPlaceholderBlock runs
						width: aFlowContext width - (2 * style placeholderPadding)))
]

{ #category : 'placing' }
GtPdfwLayout >> addProblem: aProblem [
	problems add: aProblem
]

{ #category : 'units' }
GtPdfwLayout >> addQuote: aQuoteBlock context: aFlowContext [
	| first |
	first := units size + 1.
	self addBlocks: aQuoteBlock blocks
		context: ((aFlowContext
				inQuote: (GtPdfwQuoteBar block: aQuoteBlock left: aFlowContext left))
					indentedBy: style quoteIndent).
	self
		widenUnitsFrom: first
		before: style quoteSpaceBefore
		after: style quoteSpaceAfter
]

{ #category : 'units' }
GtPdfwLayout >> addTable: aTableBlock context: aFlowContext [
	"WRITER.md §W8.4: equal columns over the available width, cell text inside a padding"
	| columns cellWidth |
	columns := aTableBlock columnCount.
	columns = 0 ifTrue: [^self].
	cellWidth := aFlowContext width / columns - (2 * style tableCellPadding).
	units add: (GtPdfwTableUnit
				block: aTableBlock
				context: aFlowContext
				spaceBefore: style tableSpaceBefore
				spaceAfter: style tableSpaceAfter
				headerRows: (aTableBlock header asHeaderRows
						collect: [:each | self cellLinesOf: each columns: columns width: cellWidth])
				rows: (aTableBlock rows
						collect: [:each | self cellLinesOf: each columns: columns width: cellWidth])
				columnCount: columns)
]

{ #category : 'units' }
GtPdfwLayout >> addTitleOf: aChapter [
	"The chapter title is a heading of level 1 (the chapter title style of §W8.1). A title without text still has one, empty, line: its unit places the chapter's destination and outline item (§W8.4)"
	| block context lines |
	block := (GtPdfwHeadingBlock level: 1
				runs: 
					{GtPdfwTextRun string: aChapter title style: (style headingStyleOfLevel: 1)})
					withOrigin: aChapter origin.
	context := self frameContext.
	lines := self linesOfRuns: block runs width: context width.
	self
		addHeading: block
		lines: (lines ifEmpty: [{GtPdfwTextLine empty}])
		context: context
		unitClass: GtPdfwTitleUnit
]

{ #category : 'placing' }
GtPdfwLayout >> advanceTo: aBottom [
	cursor := aBottom.
	gap := 0.
	isAtTop := false
]

{ #category : 'placing' }
GtPdfwLayout >> beginUnit: aUnit [
	"WRITER.md §W8.4: the gap is the largest space after and before at that place; none at the top of a frame"
	gap := isAtTop ifTrue: [0] ifFalse: [pendingSpace max: aUnit spaceBefore]
]

{ #category : 'units' }
GtPdfwLayout >> cellLinesOf: aTableRow columns: aCount width: aWidth [
	^(1 to: aCount)
		collect: [:each | self linesOfRuns: (aTableRow cellAt: each) width: aWidth]
]

{ #category : 'accessing' }
GtPdfwLayout >> chapterDestination [
	^chapterDestination
]

{ #category : 'accessing' }
GtPdfwLayout >> chapterLevel [
	^chapterLevel
]

{ #category : 'accessing' }
GtPdfwLayout >> chapterTitle [
	^chapterTitle
]

{ #category : 'placing' }
GtPdfwLayout >> endUnit: aUnit [
	pendingSpace := aUnit spaceAfter
]

{ #category : 'placing' }
GtPdfwLayout >> extend: aQuoteBar top: aTop bottom: aBottom [
	quoteExtents
		detect: [:each | each bar == aQuoteBar]
		ifFound: [:each | each includeTop: aTop bottom: aBottom]
		ifNone: 
			[quoteExtents
				add: (GtPdfwQuoteExtent bar: aQuoteBar top: aTop bottom: aBottom)]
]

{ #category : 'placing' }
GtPdfwLayout >> finishPage [
	"WRITER.md §W8.4: a quote's bar spans its part on each page"
	quoteExtents do: [:each | boxes add: (each boxIn: self)].
	pages add: (GtPdfwLaidOutPage
				pageSize: template pageSize
				index: pageIndex
				labelText: (GtPdfwDecimalLabel new textOfPageIndex: pageNumber)
				chapterTitle: chapterTitle
				isChapterStart: isChapterStart
				template: template
				boxes: boxes).
	pageIndex := pageIndex + 1.
	pageNumber := pageNumber + 1.
	isChapterStart := false
]

{ #category : 'placing' }
GtPdfwLayout >> frameBottom [
	^template frameBottom
]

{ #category : 'laying out' }
GtPdfwLayout >> frameContext [
	^GtPdfwFlowContext
		left: template frameLeft
		width: template frameWidth
		nesting: 0
		quoteBars: #()
]

{ #category : 'accessing' }
GtPdfwLayout >> frameHeight [
	^template frameHeight
]

{ #category : 'placing' }
GtPdfwLayout >> isAtTop [
	^isAtTop
]

{ #category : 'placing' }
GtPdfwLayout >> joinSpacesOf: aUnit [
	pendingSpace := pendingSpace
				max: (aUnit spaceBefore max: aUnit spaceAfter)
]

{ #category : 'placing' }
GtPdfwLayout >> lineCountFitting: aLineHeight [
	^(self spaceLeft / aLineHeight) floor max: 0
]

{ #category : 'units' }
GtPdfwLayout >> linesOfRuns: aCollectionOfRuns width: aNumber [
	^GtPdfwLineBreaker linesOfRuns: aCollectionOfRuns width: aNumber
]

{ #category : 'placing' }
GtPdfwLayout >> newPage [
	self finishPage.
	self startPage
]

{ #category : 'placing' }
GtPdfwLayout >> newPageUnlessFits: aHeight [
	"WRITER.md §W8.4: what does not fit moves to the next page, unless it is at the top of a frame"
	(isAtTop not and: [aHeight > self spaceLeft]) ifTrue: [self newPage]
]

{ #category : 'accessing' }
GtPdfwLayout >> nextHeadingDestination [
	"WRITER.md §W8.7: the k-th heading of a chapter is <chapter destination>/<k>"
	headingCount := headingCount + 1.
	^chapterDestination , '/' , headingCount printString
]

{ #category : 'placing' }
GtPdfwLayout >> pageBreak [
	"WRITER.md §W8.4: with nothing placed on the page yet it does nothing"
	isAtTop ifFalse: [self newPage]
]

{ #category : 'placing' }
GtPdfwLayout >> pageHeight [
	^template pageSize height
]

{ #category : 'laying out' }
GtPdfwLayout >> pagesOfBlocks: aCollection [
	"Blocks laid out without a chapter title"
	self
		startChapterTitled: ''
		level: 1
		destination: ''
		pageIndex: 1
		pageNumber: 1.
	self addBlocks: aCollection context: self frameContext.
	^self placeUnits
]

{ #category : 'laying out' }
GtPdfwLayout >> pagesOfChapter: aChapter firstPageIndex: anIndex firstPageNumber: aNumber [
	"WRITER.md §W8.4: every chapter starts a new page with its title"
	self
		startChapterTitled: aChapter title
		level: aChapter level
		destination: aChapter destinationName
		pageIndex: anIndex
		pageNumber: aNumber.
	self addTitleOf: aChapter.
	self addBlocks: aChapter blocks context: self frameContext.
	^self placeUnits
]

{ #category : 'placing' }
GtPdfwLayout >> placeUnits [
	units := units asArray.
	self startPage.
	units withIndexDo: [:each :index | each placeIn: self at: index].
	self resolveAnchorsAt: cursor.
	(boxes notEmpty or: [pages isEmpty]) ifTrue: [self finishPage].
	^pages asArray
]

{ #category : 'printing' }
GtPdfwLayout >> printOn: aStream [
	aStream
		nextPutAll: 'layout of ';
		nextPutAll: (GtPdfwDescriptionText quoted: chapterTitle);
		nextPutAll: ', ';
		print: pages size;
		nextPutAll: ' pages'
]

{ #category : 'accessing' }
GtPdfwLayout >> problems [
	^problems
]

{ #category : 'placing' }
GtPdfwLayout >> rectangleLeft: aLeft top: aTop width: aWidth height: aHeight [
	"From the top-down layout to PDF user space (y up)"
	^aLeft @ (self pageHeight - aTop - aHeight) extent: aWidth @ aHeight
]

{ #category : 'placing' }
GtPdfwLayout >> resolveAnchorsAt: aTop [
	"WRITER.md §W8.4: an anchor's top is that of the next block as placed"
	pendingAnchors do: [:each | boxes add: (each boxAt: aTop in: self)].
	pendingAnchors removeAll
]

{ #category : 'units' }
GtPdfwLayout >> scaleOfFigureSize: aPoint in: aFlowContext [
	"WRITER.md §W8.4: never up, at most the available width and 0.6 of the frame height; a side of size 0 (an empty element, a line) does not limit the scale"
	| scale |
	scale := 1.
	aPoint x > 0 ifTrue: [scale := scale min: aFlowContext width / aPoint x].
	aPoint y > 0
		ifTrue: 
			[scale := scale
						min: template frameHeight * style figureMaximumHeightFraction / aPoint y].
	^scale
]

{ #category : 'initialization' }
GtPdfwLayout >> setStyle: aStyle template: aPageTemplate problems: aProblemList [
	style := aStyle.
	template := aPageTemplate.
	problems := aProblemList.
	self
		startChapterTitled: ''
		level: 1
		destination: ''
		pageIndex: 1
		pageNumber: 1.
	self startPage
]

{ #category : 'placing' }
GtPdfwLayout >> spaceLeft [
	"WRITER.md §W8.4: something fits when its bottom is at or above the frame bottom"
	^self frameBottom - self top
]

{ #category : 'initialization' }
GtPdfwLayout >> startChapterTitled: aString level: anInteger destination: aName pageIndex: anIndex pageNumber: aNumber [
	chapterTitle := aString.
	chapterLevel := anInteger.
	chapterDestination := aName.
	pageIndex := anIndex.
	pageNumber := aNumber.
	isChapterStart := true.
	units := OrderedCollection new.
	pages := OrderedCollection new.
	pendingAnchors := OrderedCollection new.
	pendingSpace := 0.
	headingCount := 0
]

{ #category : 'placing' }
GtPdfwLayout >> startHeightAfter: anIndex space: aSpace [
	"WRITER.md §W8.4: the start of what follows the unit at anIndex, with the gap before it"
	anIndex >= units size ifTrue: [^0].
	^(units at: anIndex + 1)
		startHeightIn: self
		at: anIndex + 1
		after: aSpace
]

{ #category : 'placing' }
GtPdfwLayout >> startPage [
	boxes := OrderedCollection new.
	quoteExtents := OrderedCollection new.
	cursor := template frameTop.
	gap := 0.
	isAtTop := true
]

{ #category : 'accessing' }
GtPdfwLayout >> style [
	^style
]

{ #category : 'accessing' }
GtPdfwLayout >> template [
	^template
]

{ #category : 'placing' }
GtPdfwLayout >> top [
	^cursor + gap
]

{ #category : 'units' }
GtPdfwLayout >> widenUnitsFrom: anIndex before: aSpaceBefore after: aSpaceAfter [
	"WRITER.md §W8.4: a container's spaces join those of its first and last leaf"
	units size >= anIndex ifFalse: [^self].
	(units at: anIndex) widenBefore: aSpaceBefore.
	units last widenAfter: aSpaceAfter
]
