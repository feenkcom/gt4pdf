"
I turn the AST of a text snippet into blocks: lines grouped into paragraphs, lists and quotes, headings, code blocks and tables.
"
Class {
	#name : 'GtPdfwLepiterTextVisitor',
	#superclass : 'Object',
	#traits : 'TLeContentNodeVisitor',
	#classTraits : 'TLeContentNodeVisitor classTrait',
	#instVars : [
		'build',
		'paragraphStyle',
		'blocks',
		'group',
		'runs',
		'base',
		'lineBlocks',
		'afterLine',
		'afterBlock'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'parsing' }
GtPdfwLepiterTextVisitor class >> astOf: aLeSnippet [
	"WRITER.md §W11.4: Lepiter parses the text of a block quote, and of a new text snippet, only when the snippet is in a database; an unparsed text is parsed as Lepiter parses it"
	^aLeSnippet ast ifNil: [LeParser parseWithErrors: aLeSnippet string]
]

{ #category : 'instance creation' }
GtPdfwLepiterTextVisitor class >> build: aLepiterBuild paragraphStyle: anInlineStyle [
	^self new setBuild: aLepiterBuild paragraphStyle: anInlineStyle
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> addAfterLine: aCollectionOfBlocks [
	"WRITER.md §W11.4: figures and expanded code come after the line's own blocks, or after the block the line joins"
	afterLine addAll: aCollectionOfBlocks
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> addLine: aLine [
	"WRITER.md §W11.4: an empty line ends the block; a header, code block or table is a block of its own; a plain line of only an image adds no text to its paragraph (its figure still comes after the block), but a list item of only an image keeps its item"
	aLine isEmpty ifTrue: [^self endBlock].
	self convertLine: aLine.
	lineBlocks isEmpty
		ifTrue: 
			[(runs isEmpty and: [aLine isPlain and: [afterLine notEmpty]])
				ifTrue: [self addLineOfOnlyFigures]
				ifFalse: [self addLineToGroup: aLine]]
		ifFalse: [self addLineOfBlocks].
	(self lineEndCountOf: aLine) >= 2 ifTrue: [self endBlock]
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> addLineOfBlocks [
	"The text of the line before its heading, code block or table becomes a paragraph of its own"
	self endBlock.
	runs isEmpty
		ifFalse: [blocks add: (GtPdfwParagraphBlock runs: runs asArray)].
	blocks
		addAll: lineBlocks;
		addAll: afterLine
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> addLineOfOnlyFigures [
	afterBlock addAll: afterLine
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> addLineToGroup: aLine [
	"Lines of one kind form one block"
	(group acceptsKind: aLine kind)
		ifFalse: 
			[self endBlock.
			group := GtPdfwLepiterLineGroup ofKind: aLine kind].
	group addRuns: runs asArray line: aLine.
	afterBlock addAll: afterLine
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> addRun: anInlineRun [
	runs add: anInlineRun
]

{ #category : 'accessing' }
GtPdfwLepiterTextVisitor >> base [
	^base
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> blocksOfText: aStringNode [
	"WRITER.md §W11.4: the AST split into lines at end-of-line text nodes; lines of one kind form one block"
	(self linesOf: aStringNode parts) do: [:each | self addLine: each].
	self endBlock.
	^blocks asArray
]

{ #category : 'accessing' }
GtPdfwLepiterTextVisitor >> build [
	^build
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> codeLinesOf: aString language: aLanguage [
	"WRITER.md §W11.4: pharo, smalltalk and st as a snippet, smalltalk-method as a method, others plain"
	| highlighter |
	highlighter := build highlighter.
	^(#('pharo' 'smalltalk' 'st') includes: aLanguage)
		ifTrue: [highlighter snippetLines: aString]
		ifFalse: 
			[aLanguage = 'smalltalk-method'
				ifTrue: [highlighter methodSourceLines: aString]
				ifFalse: [highlighter plainLines: aString]]
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> convertLine: aLine [
	runs := OrderedCollection new.
	lineBlocks := OrderedCollection new.
	afterLine := OrderedCollection new.
	base := (GtPdfwLepiterLineGroup ofKind: aLine kind) baseStyleIn: self.
	aLine prefixText isEmpty
		ifFalse: [runs add: (GtPdfwTextRun string: aLine prefixText style: base)].
	aLine nodes do: [:each | each acceptVisitor: self]
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> endBlock [
	"The block of the lines so far, then what comes after it (figures, expanded code)"
	blocks addAll: (group blocksWith: paragraphStyle).
	blocks addAll: afterBlock.
	afterBlock := OrderedCollection new.
	group := GtPdfwLepiterNoLineGroup new
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> isEndOfLine: aNode [
	"An end-of-line node is a text node made of line ends only; no other node has such a source"
	| source |
	source := aNode source.
	^source notEmpty and: 
			[source allSatisfy: [:each | each = Character cr or: [each = Character lf]]]
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> languageOf: aString [
	| language |
	language := aString trimBoth.
	^((language beginsWith: 'language=')
		ifTrue: [language allButFirst: 'language=' size]
		ifFalse: [language]) asLowercase
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> lineEndCountOf: aLine [
	"CR, LF and CR LF each end a line"
	| source |
	aLine eol isNil ifTrue: [^0].
	source := aLine eol source.
	^(source select: [:each | each = Character lf]) size
		+ ((1 to: source size) select: 
					[:index |
					(source at: index) = Character cr
						and: [index = source size or: [(source at: index + 1) ~= Character lf]]])
				size
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> linesOf: aCollectionOfNodes [
	"As LeHtmlTextSnippetVisitor>>textLinesIn:, each line classified by LeHtmlTextLine class>>nodes:eol:"
	| lines current |
	lines := OrderedCollection new.
	current := OrderedCollection new.
	aCollectionOfNodes do: 
			[:each |
			(self isEndOfLine: each)
				ifTrue: 
					[lines add: (LeHtmlTextLine nodes: current asArray eol: each).
					current := OrderedCollection new]
				ifFalse: [current add: each]].
	lines add: (LeHtmlTextLine nodes: current asArray eol: nil).
	^lines
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> linkRunWithText: aString uri: aUri [
	^GtPdfwLinkRun
		runs: {GtPdfwTextRun string: aString style: (self style linkOf: base)}
		target: (GtPdfwUriTarget uri: aUri)
]

{ #category : 'accessing' }
GtPdfwLepiterTextVisitor >> paragraphStyle [
	^paragraphStyle
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> rowOf: aTableRowNode style: anInlineStyle [
	"A cell's text loses the spaces after its pipe, as a heading the space after its number signs"
	^GtPdfwTableRow
		cells: (aTableRowNode cells collect: 
					[:each |
					GtPdfwInlineRun
						withoutLeadingSpaces: (self runsOf: each parts base: anInlineStyle)])
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> runsOf: aCollectionOfNodes base: anInlineStyle [
	"The runs of nested nodes in another base style (headings, table cells)"
	| outerRuns outerBase |
	outerRuns := runs.
	outerBase := base.
	runs := OrderedCollection new.
	base := anInlineStyle.
	^
	[aCollectionOfNodes do: [:each | each acceptVisitor: self].
	runs asArray]
			ensure: 
				[runs := outerRuns.
				base := outerBase]
]

{ #category : 'initialization' }
GtPdfwLepiterTextVisitor >> setBuild: aLepiterBuild paragraphStyle: anInlineStyle [
	build := aLepiterBuild.
	paragraphStyle := anInlineStyle.
	blocks := OrderedCollection new.
	afterBlock := OrderedCollection new.
	group := GtPdfwLepiterNoLineGroup new.
	runs := OrderedCollection new.
	base := anInlineStyle.
	lineBlocks := OrderedCollection new.
	afterLine := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwLepiterTextVisitor >> style [
	^build style
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitBold: aBoldNode [
	self withBase: (self style boldOf: base)
		do: [aBoldNode parts do: [:each | each acceptVisitor: self]]
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitCodeBlock: aCodeBlockNode [
	"WRITER.md §W11.4: the language without a leading language=, in lower case; the code without its first and last line end"
	| language code |
	language := aCodeBlockNode language isNil
				ifTrue: ['']
				ifFalse: [self languageOf: aCodeBlockNode language value asString].
	code := self withoutOuterLineEnds: aCodeBlockNode code value asString.
	lineBlocks
		add: (GtPdfwCodeBlock lines: (self codeLinesOf: code language: language))
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitDocumenterAnnotation: anAnnotationNode [
	anAnnotationNode annotation
		acceptVisitor: (GtPdfwLepiterAnnotationVisitor textVisitor: self
				documenterNode: anAnnotationNode)
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitDoubleBracketLink: aLinkNode [
	"WRITER.md §W11.5: linkUID is the title"
	self addRun: (build linkResolver
				runForTitle: aLinkNode linkUID
				databaseId: ''
				label: aLinkNode linkUID
				style: base
				in: build)
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitExternalImageLink: anImageLinkNode [
	self addAfterLine: (build pictureBlocksOfUrl: anImageLinkNode url
				caption: anImageLinkNode label trimBoth)
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitExternalLabelUrlLink: aLinkNode [
	| label |
	label := aLinkNode label trimBoth.
	self addRun: (self
				linkRunWithText: (label isEmpty ifTrue: [aLinkNode url] ifFalse: [label])
				uri: aLinkNode url)
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitExternalUrlLink: aLinkNode [
	self addRun: (self linkRunWithText: aLinkNode url uri: aLinkNode url)
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitHeader: aHeaderNode [
	"WRITER.md §W11.4: a heading of level n + 1 (at most 6), without the space after the number signs"
	| level |
	level := aHeaderNode headerLevel + 1 min: 6.
	lineBlocks add: (GtPdfwHeadingBlock level: level
				runs: (GtPdfwInlineRun
						withoutLeadingSpaces: (self runsOf: aHeaderNode parts
								base: (self style headingStyleOfLevel: level))))
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitInlineCode: anInlineCodeNode [
	"One or two backticks delimit the code, as in LeSnippetStylerVisitor>>visitInlineCode:"
	| source delimiterSize |
	source := anInlineCodeNode code value.
	delimiterSize := (source at: 2) = $` ifTrue: [2] ifFalse: [1].
	self addRun: (GtPdfwTextRun
				string: (source copyFrom: delimiterSize + 1 to: source size - delimiterSize)
				style: (self style inlineCodeOf: base))
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitItalic: anItalicNode [
	self withBase: (self style italicOf: base)
		do: [anItalicNode parts do: [:each | each acceptVisitor: self]]
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitSmaCCError: anErrorNode [
	"WRITER.md §W11.4: an error node is shown as its source, as code"
	self addRun: (GtPdfwTextRun string: anErrorNode source
				style: (self style inlineCodeOf: base)).
	build addProblem: (GtPdfwUnsupportedAnnotation subject: anErrorNode source
				originSummary: build currentSummary)
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitSmaCCParseNode: aNode [
	"Nodes the mapping does not name (hash links, empty links) keep their source as text"
	self addRun: (GtPdfwTextRun string: aNode source style: base)
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitString: aStringNode [
	aStringNode parts do: [:each | each acceptVisitor: self]
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitTable: aTableNode [
	"WRITER.md §W11.4: header is the header row when present"
	lineBlocks
		add: (GtPdfwTableBlock header: (aTableNode header isNil
						ifTrue: [GtPdfwNoTableRow new]
						ifFalse: [self rowOf: aTableNode header style: self style tableHeaderStyle])
				rows: (aTableNode rows
						collect: [:each | self rowOf: each style: self style tableStyle]))
]

{ #category : 'visiting' }
GtPdfwLepiterTextVisitor >> visitText: aTextNode [
	self addRun: (GtPdfwTextRun string: aTextNode content style: base)
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> withBase: anInlineStyle do: aBlock [
	| outerBase |
	outerBase := base.
	base := anInlineStyle.
	aBlock ensure: [base := outerBase]
]

{ #category : 'building' }
GtPdfwLepiterTextVisitor >> withoutOuterLineEnds: aString [
	| code |
	code := aString.
	(code beginsWith: (String with: Character cr with: Character lf))
		ifTrue: [code := code allButFirst: 2]
		ifFalse: 
			[(code notEmpty
				and: [code first = Character cr or: [code first = Character lf]])
					ifTrue: [code := code allButFirst]].
	(code endsWith: (String with: Character cr with: Character lf))
		ifTrue: [^code allButLast: 2].
	^(code notEmpty
		and: [code last = Character cr or: [code last = Character lf]])
			ifTrue: [code allButLast]
			ifFalse: [code]
]
