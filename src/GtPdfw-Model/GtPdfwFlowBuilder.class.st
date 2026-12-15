"
I am the flow-level fluent API: I build the blocks of a chapter, a list item, a quote or an indent, resolving the inline styles from the document's style.
"
Class {
	#name : 'GtPdfwFlowBuilder',
	#superclass : 'Object',
	#instVars : [
		'style',
		'chapterSource',
		'paragraphStyle',
		'blocks'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFlowBuilder class >> style: aStyle chapterSource: aChapterSource [
	^self
		style: aStyle
		chapterSource: aChapterSource
		paragraphStyle: aStyle bodyStyle
]

{ #category : 'instance creation' }
GtPdfwFlowBuilder class >> style: aStyle chapterSource: aChapterSource paragraphStyle: anInlineStyle [
	^self new
		setStyle: aStyle
		chapterSource: aChapterSource
		paragraphStyle: anInlineStyle
]

{ #category : 'building' }
GtPdfwFlowBuilder >> add: aFlowBlock [
	^blocks add: aFlowBlock
]

{ #category : 'building' }
GtPdfwFlowBuilder >> anchor: aName [
	self add: (GtPdfwAnchorBlock name: aName)
]

{ #category : 'accessing' }
GtPdfwFlowBuilder >> blocks [
	^blocks asArray
]

{ #category : 'building' }
GtPdfwFlowBuilder >> bulletList: aBlock [
	self list: GtPdfwBulletListKind new do: aBlock
]

{ #category : 'building' }
GtPdfwFlowBuilder >> code: aString [
	self codeLines: (aString lines
				collect: [:each | {GtPdfwTextRun string: each style: style codeStyle}])
]

{ #category : 'building' }
GtPdfwFlowBuilder >> codeLines: aCollection [
	self add: (GtPdfwCodeBlock lines: aCollection)
]

{ #category : 'building' }
GtPdfwFlowBuilder >> figure: anImageOrForm caption: aString [
	self
		figure: anImageOrForm
		size: anImageOrForm naturalSize
		caption: aString
]

{ #category : 'building' }
GtPdfwFlowBuilder >> figure: anImageOrForm size: aPoint caption: aString [
	self add: (GtPdfwFigureBlock
				picture: anImageOrForm
				size: aPoint
				caption: (aString isEmpty
						ifTrue: [#()]
						ifFalse: [{GtPdfwTextRun string: aString style: style captionStyle}]))
]

{ #category : 'building' }
GtPdfwFlowBuilder >> heading: aString level: anInteger [
	self headingDo: [:paragraph | paragraph text: aString] level: anInteger
]

{ #category : 'building' }
GtPdfwFlowBuilder >> headingDo: aBlock level: anInteger [
	"WRITER.md §W8.2: headings have levels 2 to 6"
	| level |
	level := (anInteger max: 2) min: 6.
	self add: (GtPdfwHeadingBlock level: level
				runs: (self runsOf: aBlock base: (style headingStyleOfLevel: level)))
]

{ #category : 'building' }
GtPdfwFlowBuilder >> indented: aBlock [
	| inner |
	inner := self innerBuilderWith: paragraphStyle.
	aBlock value: inner.
	self add: (GtPdfwIndentBlock blocks: inner blocks)
]

{ #category : 'private' }
GtPdfwFlowBuilder >> innerBuilderWith: anInlineStyle [
	^GtPdfwFlowBuilder
		style: style
		chapterSource: chapterSource
		paragraphStyle: anInlineStyle
]

{ #category : 'private' }
GtPdfwFlowBuilder >> list: aListKind do: aBlock [
	| builder |
	builder := GtPdfwListBuilder
				style: style
				chapterSource: chapterSource
				paragraphStyle: paragraphStyle.
	aBlock value: builder.
	self add: (GtPdfwListBlock kind: aListKind items: builder items)
]

{ #category : 'building' }
GtPdfwFlowBuilder >> numberedList: aBlock [
	self numberedList: aBlock start: 1
]

{ #category : 'building' }
GtPdfwFlowBuilder >> numberedList: aBlock start: anInteger [
	self list: (GtPdfwNumberedListKind start: anInteger) do: aBlock
]

{ #category : 'building' }
GtPdfwFlowBuilder >> pageBreak [
	self add: GtPdfwPageBreakBlock new
]

{ #category : 'building' }
GtPdfwFlowBuilder >> paragraph: aBlock [
	self
		add: (GtPdfwParagraphBlock runs: (self runsOf: aBlock base: paragraphStyle))
]

{ #category : 'building' }
GtPdfwFlowBuilder >> placeholder: aBlock [
	"aBlock receives a paragraph builder in the placeholder style"
	self add: (GtPdfwPlaceholderBlock
				runs: (self runsOf: aBlock base: style placeholderStyle))
]

{ #category : 'printing' }
GtPdfwFlowBuilder >> printOn: aStream [
	aStream
		nextPutAll: 'flow builder, ';
		print: blocks size;
		nextPutAll: ' blocks'
]

{ #category : 'building' }
GtPdfwFlowBuilder >> quote: aBlock [
	"WRITER.md §W8.1: the paragraphs of a quote are in the quote style"
	| inner |
	inner := self innerBuilderWith: style quoteStyle.
	aBlock value: inner.
	self add: (GtPdfwQuoteBlock blocks: inner blocks)
]

{ #category : 'private' }
GtPdfwFlowBuilder >> runsOf: aBlock base: anInlineStyle [
	| builder |
	builder := GtPdfwParagraphBuilder
				style: style
				chapterSource: chapterSource
				base: anInlineStyle.
	aBlock value: builder.
	^builder runs
]

{ #category : 'initialization' }
GtPdfwFlowBuilder >> setStyle: aStyle chapterSource: aChapterSource paragraphStyle: anInlineStyle [
	style := aStyle.
	chapterSource := aChapterSource.
	paragraphStyle := anInlineStyle.
	blocks := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwFlowBuilder >> style [
	^style
]

{ #category : 'building' }
GtPdfwFlowBuilder >> table: aBlock [
	| builder |
	builder := GtPdfwTableBuilder style: style.
	aBlock value: builder.
	self add: builder tableBlock
]
