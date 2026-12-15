"
I show examples of line breaking and of each pagination rule of the layout.
"
Class {
	#name : 'GtPdfwLayoutExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'examples' }
GtPdfwLayoutExamples >> anchorTakesTheNextBlockAsPlaced [
	"WRITER.md §W8.4: an anchor's top is that of the next block as placed: here a heading that moves to the next page"
	<gtExample>
	| chapter anchor pages |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 32 into: flow.
					flow anchor: 'here'.
					flow heading: 'A heading' level: 2.
					flow
						paragraph: [:paragraph | paragraph text: (self linesOf: #('one' 'two'))]].
	anchor := chapter blocks at: 33.
	pages := self pagesOf: chapter.
	self assert: (self boxesOf: anchor in: pages first) isEmpty.
	self assert: (self commandsOf: anchor in: pages second) first description
		equals: 'destination "here" top 785.1969'.
	^pages
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> assertLines: aCollection texts: aTextArray widths: aWidthArray [
	self assert: (aCollection collect: [:each | each text]) asArray
		equals: aTextArray.
	self
		assert: (aCollection
				collect: [:each | GtPdfwDescriptionText real: each width]) asArray
		equals: aWidthArray
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> boxesOf: aBlock in: aLaidOutPage [
	^aLaidOutPage boxes select: [:each | each block == aBlock]
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> chapterWith: aBlock [
	| builder |
	builder := GtPdfwFlowBuilder style: self style
				chapterSource: GtPdfwListChapterSource new.
	aBlock value: builder.
	^GtPdfwChapter
		title: 'Pagination'
		level: 1
		destinationName: 'chapter-1'
		blocks: builder blocks
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> codeBlockSplits [
	"WRITER.md §W8.4: after 32 fillers three code lines and the padding fit; each part has its own background and padding"
	<gtExample>
	| chapter code pages backgrounds |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 32 into: flow.
					flow code: (self
								linesOf: ((1 to: 10) collect: [:each | 'line ' , each printString]))].
	code := chapter blocks last.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self lineIndexesOf: code in: pages first) equals: #(0 1 2 3).
	self assert: (self lineIndexesOf: code in: pages second)
		equals: #(0 4 5 6 7 8 9 10).
	backgrounds := pages
				collect: [:each | (self boxesOf: code in: each) first].
	self assert: (backgrounds collect: [:each | each rectangle height])
		equals: 
			{8 + (3 * 11).
			8 + (7 * 11)}.
	self
		assert: (backgrounds collect: [:each | each commands first description])
		equals: #('fill rect 56.6929 64.1969 481.8898 41 rgb 0.9501 0.9501 0.9501' 'fill rect 56.6929 700.1969 481.8898 85 rgb 0.9501 0.9501 0.9501').
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> codeLineContinues [
	"WRITER.md §W8.3: a code line wider than the block is cut after the last character that fits and continues indented by two spaces"
	<gtExample>
	| style runs lines spaceWidth |
	style := self style.
	runs :=
			{GtPdfwTextRun
				string: (String new: 30 withAll: $x) , ' ' , (String new: 30 withAll: $y)
				style: style codeStyle}.
	lines := (GtPdfwLineBreaker runs: runs tabWidth: style codeTabWidth)
				codeLinesAt: 100
				continuationSpaces: style codeContinuationSpaces.
	spaceWidth := style codeStyle widthOf: Character space.
	self assert: spaceWidth equals: 51 / 10.
	self assert: (lines collect: [:each | each indent])
		equals: 
			{0.
			2 * spaceWidth.
			2 * spaceWidth.
			2 * spaceWidth}.
	self assert: (lines collect: [:each | each text size])
		equals: #(19 17 17 8).
	self assert: (lines allSatisfy: [:each | each width <= 100]).
	^lines
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> commandsOf: aBlock in: aLaidOutPage [
	^(self boxesOf: aBlock in: aLaidOutPage)
		flatCollect: [:each | each commands]
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> decorationsOfAPage [
	"WRITER.md §W8.5: the chapter title cut with an ellipsis in the header (not on the chapter's first page), the page label centred in the footer"
	<gtExample>
	| title chapter pages header footers |
	title := String new: 200 withAll: $W.
	chapter := GtPdfwChapter
				title: title
				level: 1
				destinationName: 'long'
				blocks: (self chapterWith: [:flow | self fillers: 40 into: flow]) blocks.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self template decorate: pages first) size equals: 1.
	header := (self template decorate: pages second) first.
	self assert: header glyphRun string last equals: (Character value: 16r2026).
	self assert: header glyphRun width <= self template frameWidth.
	self
		assert: header glyphRun width + (self template decorationStyle widthOf: $W)
				> self template frameWidth.
	self assert: header position
		equals: self template frameLeft @ (self template pageSize height - 34).
	footers := pages collect: [:each | (self template decorate: each) last].
	self assert: (footers collect: [:each | each glyphRun string])
		equals: #('1' '2').
	self assert: (footers
				collect: [:each | each position x + (each glyphRun width / 2)])
		equals: 
			{self template pageSize width / 2.
			self template pageSize width / 2}.
	self assert: (GtPdfwPlainTemplate a4 decorate: pages second) isEmpty.
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> figureMovesWithItsCaption [
	"WRITER.md §W8.4: 88.5 points are left after 30 fillers; a figure of 100 and its caption move together, centred"
	<gtExample>
	| chapter figure pages boxes |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 30 into: flow.
					flow figure: self rectangleForm caption: 'A form of 200 by 100'].
	figure := chapter blocks last.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self boxesOf: figure in: pages first) isEmpty.
	boxes := self boxesOf: figure in: pages second.
	self assert: (boxes collect: [:each | each lineIndex]) asArray
		equals: #(0 1).
	self assert: (self topOf: boxes first) equals: self template frameTop.
	self assert: boxes first rectangle
		equals: ((self template frameLeft + ((self template frameWidth - 200) / 2))
				@ (self template frameBottom - 100) extent: 200 @ 100).
	self assert: boxes first commands first description
		equals: 'form 1 commands matrix 1 0 0 1 197.6378 685.1969'.
	self assert: (self topOf: boxes second)
		equals: self template frameTop + 100 + 2.
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> figureScaledDown [
	"WRITER.md §W8.4: scaled down, never up, to the available width and 0.6 of the frame height"
	<gtExample>
	| wide tall small chapter pages sizes |
	wide := GtPdfwForm bounds: (0 @ 0 extent: 1000 @ 100) commands: #().
	tall := GtPdfwForm bounds: (0 @ 0 extent: 100 @ 1000) commands: #().
	small := GtPdfwForm bounds: (0 @ 0 extent: 20 @ 10) commands: #().
	chapter := self chapterWith: 
					[:flow |
					flow figure: wide caption: ''.
					flow figure: tall caption: ''.
					flow figure: small caption: ''].
	pages := self pagesOf: chapter.
	sizes := chapter blocks collect: 
					[:block |
					(pages flatCollect: [:each | self boxesOf: block in: each]) first
						rectangle extent].
	self assert: sizes first
		equals: self template frameWidth @ (self template frameWidth / 10).
	self assert: sizes second
		equals: (self template frameHeight * 3 / 50)
				@ (self template frameHeight * 3 / 5).
	self assert: sizes third equals: 20 @ 10.
	^pages
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> fillers: aCount into: aFlowBuilder [
	"One-line paragraphs: after the title (26 + 14), the k-th ends 20 k + 34 below the frame top"
	1 to: aCount
		do: 
			[:each |
			aFlowBuilder
				paragraph: [:paragraph | paragraph text: 'Filler ' , each printString]]
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> gapsAreTheLargestSpace [
	"WRITER.md §W8.4: between leaf blocks the gap is the largest space after and before at that place; containers add theirs"
	<gtExample>
	| style chapter pages tops paragraph heading item code |
	style := self style.
	chapter := self chapterWith: 
					[:flow |
					flow paragraph: [:aParagraph | aParagraph text: 'A paragraph'].
					flow heading: 'A heading' level: 3.
					flow bulletList: [:list | list item: 'an item'].
					flow code: 'code'.
					flow paragraph: [:aParagraph | aParagraph text: 'After']].
	pages := self pagesOf: chapter.
	tops := chapter blocks collect: 
					[:each |
					self
						topOf: (pages first boxes detect: 
									[:box |
									box block == each or: 
											[each children notEmpty
												and: [box block == each children first children first]]])].
	paragraph := (style headingLineHeightOfLevel: 1)
				+ ((style headingSpaceAfterOfLevel: 1) max: style bodySpaceBefore).
	heading := paragraph + style bodyLineHeight
				+ (style bodySpaceAfter max: (style headingSpaceBeforeOfLevel: 3)).
	item := heading + (style headingLineHeightOfLevel: 3)
				+ ((style headingSpaceAfterOfLevel: 3) max: style listSpaceBefore).
	code := item + style bodyLineHeight
				+ (style listSpaceAfter max: style codeSpaceBefore).
	self assert: (tops collect: [:each | each - self template frameTop])
		equals: 
			{paragraph.
			heading.
			item.
			code.
			code + (2 * style codePadding) + style codeLineHeight
				+ (style codeSpaceAfter max: style bodySpaceBefore)}.
	self assert: (tops collect: [:each | each - self template frameTop])
		equals: #(40 66 87 107 132).
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> headingStaysWithNext [
	"WRITER.md §W8.4: after 32 fillers the heading fits, but not with 2 lines of the paragraph after it"
	<gtExample>
	| chapter heading pages destination |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 32 into: flow.
					flow heading: 'A heading' level: 2.
					flow
						paragraph: [:paragraph | paragraph text: (self linesOf: #('one' 'two' 'three'))]].
	heading := chapter blocks at: 33.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self boxesOf: heading in: pages first) isEmpty.
	self assert: pages first boxes last block equals: (chapter blocks at: 32).
	self assert: (self topOf: (self boxesOf: heading in: pages second) first)
		equals: self template frameTop.
	destination := (self commandsOf: heading in: pages second) first.
	self assert: destination description
		equals: 'destination "chapter-1/1" top 785.1969'.
	self assert: (self lineIndexesOf: chapter blocks last in: pages second)
		equals: #(1 2 3).
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> inlineCodeBackground [
	"WRITER.md §W8.1, §W8.3: inline code in mono at 0.9 of the size on gray 0.93, the background under the fragment without trailing spaces"
	<gtExample>
	| chapter pages commands background code |
	chapter := self chapterWith: 
					[:flow |
					flow paragraph: 
							[:paragraph |
							paragraph
								text: 'Evaluate ';
								code: '3 + 4 ';
								text: 'now']].
	pages := self pagesOf: chapter.
	commands := self commandsOf: chapter blocks first in: pages first.
	background := commands first.
	code := commands detect: 
					[:each |
					each isContent and: 
							[each glyphTexts notEmpty
								and: [each glyphRun face = GtPdfwFonts monoRegular]]].
	self assert: code glyphRun fontSize equals: 9.
	self assert: background path bounds width
		equals: (code glyphRun face glyphRunFor: '3 + 4' size: 9) width.
	self assert: background path bounds height equals: 14.
	self assert: background path bounds left equals: code position x.
	self assert: background color equals: (Color gray: 0.93).
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksAcrossRuns [
	"WRITER.md §W8.3: a piece may hold parts of several runs; a fragment is one run's part of a line"
	<gtExample>
	| style block lines |
	style := self style.
	block := GtPdfwParagraphBlock runs: 
					{GtPdfwTextRun string: 'Open Glam' style: style bodyStyle.
					GtPdfwTextRun string: 'orous Toolkit now'
						style: (style boldOf: style bodyStyle)}.
	lines := block linesAt: 80.
	self assert: (lines collect: [:each | each text])
		equals: #('Open Glamorous' 'Toolkit now').
	self assert: (lines first fragments collect: [:each | each string])
		equals: #('Open Glam' 'orous').
	self assert: lines first fragments second x
		equals: (style bodyStyle widthOfString: 'Open Glam').
	^block
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksAtExactWidth [
	"EXPECTED-FACTS W6.1 P5: a line exactly as wide as the available width fits"
	<gtExample>
	| block |
	block := self paragraphOf: 'The quick brown fox jumps'.
	self assert: (self style bodyStyle widthOfString: 'The quick brown')
		equals: 6979 / 100.
	self
		assertLines: (block linesAt: 6979 / 100)
		texts: #('The quick brown' 'fox jumps')
		widths: #('69.79' '40.74').
	self
		assertLines: (block linesAt: 6979 / 100 - (1 / 1000))
		texts: #('The quick' 'brown fox' 'jumps')
		widths: #('40.72' '41.87' '25.94').
	^block
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksAtLineEnds [
	"EXPECTED-FACTS W6.1 P3: CR, LF and CR LF each end a line"
	<gtExample>
	| block |
	block := self
				paragraphOf: 'First line' , String cr
						, 'Second line, after a carriage return' , String crlf
						, 'Third after CR LF' , String lf
						, 'Fourth'.
	self
		assertLines: (block linesAt: 100)
		texts: #('First line' 'Second line, after a' 'carriage return' 'Third after CR LF' 'Fourth')
		widths: #('35.88' '80.04' '62.23' '69.25' '28.09').
	^block
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksKeepLeadingSpaces [
	"EXPECTED-FACTS W6.1 P4"
	<gtExample>
	| block |
	block := self paragraphOf: '   Indented start of a paragraph that wraps'.
	self
		assertLines: (block linesAt: 90)
		texts: #('   Indented start of a' 'paragraph that' 'wraps')
		widths: #('82.81' '62.88' '25.43').
	^block
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksLeadingSpacesBeforeTooWideWord [
	"WRITER.md §W8.3: a too-wide piece after nothing but leading spaces continues that line and is cut there"
	<gtExample>
	| block lines |
	block := self paragraphOf: '  Pneumonoultramicroscopic'.
	lines := block linesAt: 60.
	self assert: lines first text equals: '  Pneumonoul'.
	self
		assert: (lines allButFirst allSatisfy: [:each | each text first ~= $ ]).
	self assert: (String
				streamContents: [:aStream | lines do: [:each | aStream nextPutAll: each text]])
		equals: '  Pneumonoultramicroscopic'.
	^block
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksOfHardLines [
	"EXPECTED-FACTS W6.1 P6: a hard line keeps its leading spaces, two line ends make an empty line, a final line end adds none; an empty paragraph has no line"
	<gtExample>
	| block |
	block := self
				paragraphOf: 'First' , String lf , '  second keeps two spaces' , String lf
						, String lf , 'after an empty line'
						, String lf.
	self
		assertLines: (block linesAt: 100)
		texts: #('First' '  second keeps two' 'spaces' '' 'after an empty line')
		widths: #('18.44' '78.74' '28.49' '0' '78.57').
	self assert: ((self paragraphOf: '') linesAt: 100) isEmpty.
	^block
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksSpacesStayWithWord [
	"EXPECTED-FACTS W6.1 P2"
	<gtExample>
	| block |
	block := self
				paragraphOf: 'Several   spaces   stay   with   the   word before them.'.
	self
		assertLines: (block linesAt: 80)
		texts: #('Several   spaces' 'stay   with   the' 'word before them.')
		widths: #('65.48' '61.52' '77.44').
	self
		assertLines: (block linesAt: 120)
		texts: #('Several   spaces   stay   with' 'the   word before them.')
		widths: #('113.22' '97.22').
	^block
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> lineBreaksWordWiderThanLine [
	"EXPECTED-FACTS W6.1 P1"
	<gtExample>
	| block |
	block := self
				paragraphOf: 'Pneumonoultramicroscopicsilicovolcanoconiosis is a long word.'.
	self
		assertLines: (block linesAt: 60)
		texts: #('Pneumonoult' 'ramicroscopic' 'silicovolcanoc' 'oniosis is a' 'long word.')
		widths: #('57.5' '59.45' '59.33' '45.3' '44.59').
	self
		assertLines: (block linesAt: 100)
		texts: #('Pneumonoultramicrosc' 'opicsilicovolcanoconio' 'sis is a long word.')
		widths: #('98.96' '96.09' '73.12').
	self
		assertLines: (block linesAt: 150)
		texts: #('Pneumonoultramicroscopicsilicovo' 'lcanoconiosis is a long word.')
		widths: #('148.68' '119.49').
	^block
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> lineIndexesOf: aBlock in: aLaidOutPage [
	^((self boxesOf: aBlock in: aLaidOutPage)
		collect: [:each | each lineIndex]) asArray
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> linesOf: aCollection [
	^String lf join: aCollection
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> listMarkersRightAligned [
	"WRITER.md §W8.1: markers right-aligned 4 before the item's text, in the face and size of its first line"
	<gtExample>
	| chapter pages bullets numbers itemLeft |
	chapter := self chapterWith: 
					[:flow |
					flow bulletList: 
							[:list |
							list
								item: 'first';
								itemDo: [:item | item paragraph: [:paragraph | paragraph bold: 'bold item']]].
					flow numberedList: 
							[:list |
							list
								item: 'third';
								item: 'fourth']
						start: 3].
	pages := self pagesOf: chapter.
	itemLeft := self template frameLeft + 14.
	bullets := (self commandsOf: chapter blocks first in: pages first)
				, ((chapter blocks first items flatCollect: [:each | each blocks])
						flatCollect: [:each | self commandsOf: each in: pages first]).
	bullets := bullets
				select: [:each | each glyphRun string = (String with: (Character value: 16r2022))].
	self assert: bullets size equals: 2.
	self assert: bullets second glyphRun face equals: GtPdfwFonts sansBold.
	self assert: (bullets
				allSatisfy: [:each | each position x + each glyphRun width = (itemLeft - 4)]).
	numbers := ((chapter blocks second items
				flatCollect: [:each | each blocks])
					flatCollect: [:each | self commandsOf: each in: pages first])
					select: [:each | each glyphRun string last = $.].
	self assert: (numbers collect: [:each | each glyphRun string]) asArray
		equals: #('3.' '4.').
	self assert: (numbers
				allSatisfy: [:each | each position x + each glyphRun width = (itemLeft - 4)]).
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> nestingStopsAtFiveLevels [
	"WRITER.md §W8.1: nesting indents 12 per level, at most 5 levels"
	<gtExample>
	| chapter pages lefts innermost |
	chapter := self chapterWith: 
					[:flow |
					| inner |
					inner :=
							[:builder :depth |
							builder
								paragraph: [:paragraph | paragraph text: 'depth ' , depth printString].
							depth < 7
								ifTrue: [builder indented: [:nested | inner value: nested value: depth + 1]]].
					inner value: flow value: 0].
	pages := self pagesOf: chapter.
	lefts := (pages first boxes allButFirst
				collect: [:each | each rectangle left - self template frameLeft]) asArray.
	self assert: lefts equals: #(0 12 24 36 48 60 60 60).
	innermost := pages first boxes last.
	self assert: innermost commands first glyphRun string equals: 'depth 7'.
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> overfullPlaceholder [
	"WRITER.md §W8.4: a placeholder of 90 lines is taller than the frame: it never splits, so it overflows, and is a problem"
	<gtExample>
	| chapter problems pages |
	chapter := self chapterWith: 
					[:flow |
					flow placeholder: 
							[:builder |
							builder
								text: (self linesOf: ((1 to: 90) collect: [:each | each printString]))]].
	problems := GtPdfwProblemList new.
	pages := (GtPdfwLayout
				style: self style
				template: self template
				problems: problems)
					pagesOfChapter: chapter
					firstPageIndex: 1
					firstPageNumber: 1.
	self assert: pages size equals: 2.
	self assert: (problems asArray collect: [:each | each class])
		equals: {GtPdfwOverfullBox}.
	self assert: (problems asArray first description
				beginsWith: 'A box does not fit in the frame and overflows the page: placeholder').
	^problems asArray first
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> overfullTableHeader [
	"WRITER.md §W8.4, §W1 (no silent loss): a header row taller than the frame overflows on every part of the table, so every row it pushes below the frame overflows as well; the header is reported once, and each row"
	<gtExample>
	| chapter problems pages |
	chapter := self chapterWith: 
					[:flow |
					flow table: 
							[:builder |
							builder
								header: 
										{'tall'.
										self tallCell};
								row: #('one' 'row');
								row: #('two' 'rows')]].
	problems := GtPdfwProblemList new.
	pages := self pagesOf: chapter problems: problems.
	self assert: pages size equals: 3.
	self assert: (problems asArray collect: [:each | each description])
		equals: #('A box does not fit in the frame and overflows the page: table 1 header and 2 rows, 2 columns, line 1' 'A box does not fit in the frame and overflows the page: table 1 header and 2 rows, 2 columns, line 2' 'A box does not fit in the frame and overflows the page: table 1 header and 2 rows, 2 columns, line 3').
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> overfullTableRow [
	"WRITER.md §W8.4: a row of 70 lines (846 points) is taller than the frame: it is placed alone, overflows, and is a problem"
	<gtExample>
	| chapter table problems pages |
	chapter := self overfullTableRowChapter.
	table := chapter blocks first.
	problems := GtPdfwProblemList new.
	pages := self pagesOf: chapter problems: problems.
	self assert: pages size equals: 3.
	self assert: (pages collect: [:each | self lineIndexesOf: table in: each])
		equals: #(#(1 2 0) #(1 3 0) #(1 4 0)).
	self
		assert: (self boxesOf: table in: pages second) second rectangle height
		equals: 70 * 12 + 6.
	self assert: problems size equals: 1.
	self assert: problems asArray first class equals: GtPdfwOverfullBox.
	self assert: problems asArray first description
		equals: 'A box does not fit in the frame and overflows the page: table 1 header and 3 rows, 2 columns, line 3'.
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> overfullTableRowChapter [
	<gtExample>
	^self chapterWith: 
			[:flow |
			flow table: 
					[:builder |
					builder
						header: #('Name' 'Value');
						row: #('short' 'row');
						row: 
								{'tall'.
								self tallCell};
						row: #('after' 'it')]]
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> pageBreakAtTopOfFrame [
	"WRITER.md §W8.4: a page break ends the page; with nothing placed on the page yet it does nothing"
	<gtExample>
	| chapter pages anchor |
	chapter := self chapterWith: 
					[:flow |
					flow paragraph: [:paragraph | paragraph text: 'Before the break'].
					flow pageBreak.
					flow pageBreak.
					flow anchor: 'after-the-break'.
					flow paragraph: [:paragraph | paragraph text: 'After the break']].
	anchor := chapter blocks at: 4.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self commandsOf: anchor in: pages second) first description
		equals: 'destination "after-the-break" top 785.1969'.
	self assert: (self
				topOf: (self boxesOf: chapter blocks last in: pages second) first)
		equals: self template frameTop.
	^pages
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> pagesOf: aChapter [
	^GtPdfwLayout default
		pagesOfChapter: aChapter
		firstPageIndex: 1
		firstPageNumber: 1
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> pagesOf: aChapter problems: aProblemList [
	^(GtPdfwLayout
		style: self style
		template: self template
		problems: aProblemList)
			pagesOfChapter: aChapter
			firstPageIndex: 1
			firstPageNumber: 1
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> paragraphOf: aString [
	^GtPdfwParagraphBlock
		runs: {GtPdfwTextRun string: aString style: self style bodyStyle}
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> paragraphOfThreeLinesMoves [
	"WRITER.md §W8.4: two lines fit after 33 fillers; a paragraph of fewer than 4 lines moves whole"
	<gtExample>
	| chapter paragraph pages |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 33 into: flow.
					flow
						paragraph: [:paragraph | paragraph text: (self linesOf: #('one' 'two' 'three'))]].
	paragraph := chapter blocks last.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self lineIndexesOf: paragraph in: pages first) isEmpty.
	self assert: (self lineIndexesOf: paragraph in: pages second)
		equals: #(1 2 3).
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> paragraphSplitsTwoAndTwo [
	"WRITER.md §W8.4: three lines fit after 32 fillers, but a paragraph of 4 lines keeps 2 on each side"
	<gtExample>
	| chapter paragraph pages |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 32 into: flow.
					flow
						paragraph: [:paragraph | paragraph text: (self linesOf: #('one' 'two' 'three' 'four'))]].
	paragraph := chapter blocks last.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self lineIndexesOf: paragraph in: pages first) equals: #(1 2).
	self assert: (self lineIndexesOf: paragraph in: pages second)
		equals: #(3 4).
	self
		assert: (self topOf: (self boxesOf: paragraph in: pages second) first)
		equals: self template frameTop.
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> quoteBarOnEachPage [
	"WRITER.md §W8.1: a quote's bar spans its part on each page, its left edge at the quote's left edge"
	<gtExample>
	| chapter quote pages bars |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 31 into: flow.
					flow quote: 
							[:inner |
							1 to: 4
								do: 
									[:each |
									inner paragraph: 
											[:paragraph |
											paragraph
												text: 'Quoted ' , each printString;
												bold: ' bold']]]].
	quote := chapter blocks last.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	bars := pages collect: [:each | self boxesOf: quote in: each].
	self assert: (bars collect: [:each | each size]) equals: #(1 1).
	self assert: (bars collect: [:each | each first rectangle left])
		equals: 
			{self template frameLeft.
			self template frameLeft}.
	self assert: (bars collect: [:each | each first rectangle width])
		equals: #(2 2).
	self assert: (bars collect: [:each | each first rectangle height])
		equals: 
			{3 * 14 + (2 * 6).
			14}.
	self
		assert: (self commandsOf: quote blocks first in: pages first) last glyphRun
				face
		equals: GtPdfwFonts sansBoldItalic.
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> rectangleForm [
	<gtExample>
	| form |
	form := GtPdfwForm bounds: (0 @ 0 extent: 200 @ 100)
				commands: 
					{GtPdfwFillCommand
						path: (GtPdfwPath rectangle: (0 @ 0 extent: 200 @ 100))
						color: Color blue
						rule: GtPdfwNonZeroRule new}.
	self assert: form naturalSize equals: 200 @ 100.
	^form
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> style [
	^GtPdfwStyle default
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> tableSplitsWithHeaderRepeated [
	"WRITER.md §W8.4: a table splits between rows, repeats its header row and strokes each part after its texts"
	<gtExample>
	| chapter table pages |
	chapter := self chapterWith: 
					[:flow |
					self fillers: 32 into: flow.
					flow table: 
							[:builder |
							builder header: #('Name' 'Value').
							1 to: 10
								do: 
									[:each |
									builder row: 
											{'row ' , each printString.
											each printString}]]].
	table := chapter blocks last.
	pages := self pagesOf: chapter.
	self assert: pages size equals: 2.
	self assert: (self lineIndexesOf: table in: pages first) equals: #(1 2 0).
	self assert: (self lineIndexesOf: table in: pages second)
		equals: #(1 3 4 5 6 7 8 9 10 11 0).
	self assert: ((self boxesOf: table in: pages second) first commands
				collect: [:each | each glyphRun string])
		equals: #('Name' 'Value').
	self
		assert: ((self boxesOf: table in: pages second) last commands
				collect: [:each | each class]) asSet
		equals: (Set with: GtPdfwStrokeCommand).
	self assert: (self boxesOf: table in: pages second) last commands size
		equals: 11 + 3.
	^pages
]

{ #category : 'examples' }
GtPdfwLayoutExamples >> tabsBecomeSpaces [
	"WRITER.md §W8.3: tabs become one space in text and four in code; other characters below U+0020 are dropped"
	<gtExample>
	| style text line codeLine |
	style := self style.
	text := 'a' , String tab , 'b' , (String with: (Character value: 7)) , 'c'.
	line := ((self paragraphOf: text) linesAt: 200) first.
	self assert: line text equals: 'a bc'.
	codeLine := ((GtPdfwLineBreaker
				runs: {GtPdfwTextRun string: text style: style codeStyle}
				tabWidth: style codeTabWidth) codeLinesAt: 200 continuationSpaces: 2)
				first.
	self assert: codeLine text equals: 'a    bc'.
	^
	{line.
	codeLine}
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> tallCell [
	"A table cell of 70 lines, taller than the A4 frame"
	^self linesOf: ((1 to: 70) collect: [:each | each printString])
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> template [
	^GtPdfwPageTemplate a4
]

{ #category : 'helpers' }
GtPdfwLayoutExamples >> topOf: aLayoutBox [
	"Top-down, from the top of an A4 page"
	^self template pageSize height - aLayoutBox rectangle corner y
]
