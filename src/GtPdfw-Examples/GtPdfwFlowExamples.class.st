"
I show examples of flow documents: the flow builder, the table of contents, outline and labels, single chapters, the player and streaming.
"
Class {
	#name : 'GtPdfwFlowExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'helpers' }
GtPdfwFlowExamples >> assertRetainedStateFrom: anEarlierState to: aLaterState chapters: aChapterCount source: aGeneratedChapterSource [
	"WRITER.md §W14.3 W6: one page reference per page (and its two objects), one destination per chapter and heading, one outline item per chapter and heading of level 2-3, nothing else"
	| expected |
	expected := Dictionary new.
	expected
		at: 'page references' put: 2 * aChapterCount;
		at: 'objects (offset, MD5, kind)' put: 2 * 2 * aChapterCount;
		at: 'destinations'
			put: aChapterCount * (1 + aGeneratedChapterSource headingsPerChapter);
		at: 'outline items'
			put: aChapterCount
					* (1 + aGeneratedChapterSource outlineHeadingsPerChapter).
	anEarlierState counts do: 
			[:each |
			| growth |
			growth := (aLaterState countOf: each key) - each value.
			self assert: growth = (expected at: each key ifAbsent: [0])
				description: [each key , ' grew by ' , growth printString]]
]

{ #category : 'examples' }
GtPdfwFlowExamples >> boldItalicRun [
	"WRITER.md §W8.2: boldItalic: writes its run in the bold italic face of the paragraph's family"
	<gtExample>
	| document paragraph |
	document := GtPdfwFlowDocument new.
	document chapter: 'Faces'
		do: [:flow | flow paragraph: [:builder | builder boldItalic: 'both']].
	paragraph := (document chapterSource chapterAt: 1) blocks first.
	self assert: paragraph runs first style face postScriptName
		equals: 'SourceSansPro-BoldItalic'.
	GtPdfwOracle assertedCheckOf: document execution.
	^paragraph
]

{ #category : 'examples' }
GtPdfwFlowExamples >> chapterAlone [
	"WRITER.md §W8.6: a chapter alone, same style and template, no table of contents; its link to another chapter is undefined, as expected"
	<gtExample>
	| document execution |
	document := self smallBook chapterAt: 1.
	self assert: document hasTableOfContents not.
	self assert: (document chapterSource destinationNameAt: 1)
		equals: 'chapter-1'.
	execution := document execution.
	self assert: execution pageCount equals: 1.
	self assert: (execution problems collect: [:each | each class])
		equals: {GtPdfwUndefinedDestination}.
	self
		assert: ((self objectBytesOf: 1 in: execution)
				includesSubstring: '/PageLabels') not.
	self assert: (self textsOfPage: 1 in: execution) first equals: '1'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> chapterPlayer [
	"WRITER.md §W10.3, §W10.7: a book is stepped chapter by chapter"
	<gtExample>
	| player |
	player := GtPdfwPlayer on: (self smallBook chapterAt: 1).
	player runToEndOfPage.
	self assert: player execution currentCommand isEndPage.
	player stepBack.
	self assert: player execution currentCommand isEndPage not.
	player runTo: player commands size.
	self assert: player execution isFinished.
	self assert: player execution pageCount equals: 1.
	GtPdfwOracle assertedCheckOf: player execution.
	^player
]

{ #category : 'examples' }
GtPdfwFlowExamples >> chapterTitlesWithoutTextOrWithControlCharacters [
	"WRITER.md §W8.4, §W8.5, §W8.7: a chapter with an empty title still has its destination and outline item, and a title with a line end and a tab is one line in the table of contents and the header, without missing glyphs"
	<gtExample>
	| document execution writer |
	document := GtPdfwFlowDocument new.
	document chapter: ''
		do: [:flow | flow paragraph: [:paragraph | paragraph text: 'first']].
	document
		chapter: 'First' , (String with: Character lf) , 'line'
				, (String with: Character tab) , 'tab'
		do: 
			[:flow |
			flow
				paragraph: [:paragraph | paragraph text: 'second'];
				pageBreak;
				paragraph: [:paragraph | paragraph text: 'with a header']].
	execution := document execution.
	self assert: execution problems isEmpty.
	writer := execution target documentWriter.
	self assert: writer outline itemCount equals: 2.
	self assert: (writer destinations collect: [:each | each name]) asArray
		equals: #('chapter-1' 'chapter-2').
	self
		assert: ((self textsOfPage: 1 in: execution) includes: 'First line tab').
	self assert: (self textsOfPage: 4 in: execution) first
		equals: 'First line tab'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> figureWithAZeroSide [
	"WRITER.md §W8.4: a figure whose natural height is 0 (a horizontal line, an empty element) is scaled by its width alone and drawn, instead of dividing by zero"
	<gtExample>
	| line form document execution formCommand |
	line := GtPdfwStrokeCommand
				path: (GtPdfwPath build: 
							[:path |
							path
								moveTo: 0 @ 0;
								lineTo: 1000 @ 0])
				color: Color black
				style: GtPdfwStrokeStyle default.
	form := GtPdfwForm bounds: (0 @ 0 extent: 1000 @ 0) commands: {line}.
	document := GtPdfwFlowDocument new.
	document chapter: 'A line'
		do: 
			[:flow |
			flow
				figure: form
				size: form bounds extent
				caption: 'zero height'].
	execution := document execution.
	self assert: execution problems isEmpty.
	formCommand := (execution records first commandRecords
				detect: [:each | each command description beginsWith: 'form']) command.
	self assert: formCommand transform a equals: 4818898 / 10000 / 1000.
	self assert: formCommand transform d equals: 1.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> headingLevelsStayBetweenTwoAndSix [
	"WRITER.md §W8.2: a heading block has a level from 2 to 6, so a lower level becomes 2 and a deeper one 6"
	<gtExample>
	| document chapter |
	document := GtPdfwFlowDocument new.
	document chapter: 'Levels'
		do: 
			[:flow |
			flow heading: 'one' level: 1.
			flow heading: 'seven' level: 7].
	chapter := document chapterSource chapterAt: 1.
	self assert: (chapter blocks collect: [:each | each level]) asArray
		equals: #(2 6).
	^chapter
]

{ #category : 'examples' }
GtPdfwFlowExamples >> listItemStartingWithAnAnchor [
	"WRITER.md §W8.4: a list marker is drawn with the first line of its item, also when the item starts with an anchor"
	<gtExample>
	| document execution descriptions marker |
	document := GtPdfwFlowDocument new.
	document chapter: 'A list'
		do: 
			[:flow |
			flow bulletList: 
					[:list |
					list
						item: 'one';
						itemDo: 
								[:item |
								item
									anchor: 'two';
									paragraph: [:paragraph | paragraph text: 'two']]]].
	execution := document execution.
	descriptions := (execution records first commandRecords
				collect: [:each | each command description]) asArray.
	marker := 'text "' , (String with: $\)
				, 'u2022" SourceSansPro-Regular 10 at 63.6529 '.
	self assert: (descriptions copyFrom: 6 to: 10)
		equals: 
			{marker , '733.3569'.
			'text "one" SourceSansPro-Regular 10 at 70.6929 733.3569'.
			'destination "two" top 725.1969'.
			marker , '713.3569'.
			'text "two" SourceSansPro-Regular 10 at 70.6929 713.3569'}.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> numberedListFromOne [
	"WRITER.md §W8.2: numberedList: starts at 1"
	<gtExample>
	| document list |
	document := GtPdfwFlowDocument new.
	document chapter: 'Steps'
		do: 
			[:flow |
			flow numberedList: 
					[:builder |
					builder
						item: 'first';
						item: 'second']].
	list := (document chapterSource chapterAt: 1) blocks first.
	self assert: list kind start equals: 1.
	self assert: list items size equals: 2.
	^list
]

{ #category : 'helpers' }
GtPdfwFlowExamples >> objectBytesOf: aNumber in: anExecution [
	^GtPdfwNavigationExamples new objectBytesOf: aNumber in: anExecution
]

{ #category : 'helpers' }
GtPdfwFlowExamples >> orangeForm [
	| form |
	form := Form extent: 120 @ 80 depth: 32.
	form fillColor: Color orange.
	^form
]

{ #category : 'examples' }
GtPdfwFlowExamples >> overfullRowDocument [
	"The layout's problems are the execution's problems, after the target's: the link to an undefined destination comes before the overfull row"
	<gtExample>
	| document execution |
	document := GtPdfwFlowDocument new.
	document chapterSource: ((GtPdfwListChapterSource new)
				addChapterTitled: 'Overfull'
					style: document style
					do: 
						[:flow |
						flow
							paragraph: [:paragraph | paragraph link: 'nowhere' toDestination: 'nowhere'].
						GtPdfwLayoutExamples new overfullTableRowChapter blocks
							do: [:each | flow add: each]];
				yourself).
	execution := document execution.
	self assert: execution pageCount equals: 3.
	self assert: (execution problems collect: [:each | each class])
		equals: 
			{GtPdfwUndefinedDestination.
			GtPdfwOverfullBox}.
	self assert: execution source problems size equals: 1.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> plainTemplateOnLetter [
	"WRITER.md §W8.5: GtPdfwPlainTemplate draws nothing; Letter pages"
	<gtExample>
	| document execution |
	document := GtPdfwFlowDocument new.
	document template: GtPdfwPlainTemplate letter.
	document chapter: 'Plain'
		do: [:flow | flow paragraph: [:p | p text: 'No header, no footer.']].
	execution := document execution.
	self assert: execution records first pageSize equals: GtPdfwPageSize letter.
	self assert: (self textsOfPage: 1 in: execution)
		equals: #('Plain' 'No header, no footer.').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> playerKeepsTheLayoutProblems [
	"WRITER.md §W10.3, §W12: a script or a player made from a flow document keeps the problems found while laying it out"
	<gtExample>
	| document player |
	document := GtPdfwFlowDocument new.
	document chapter: 'Tall'
		do: 
			[:flow |
			flow table: 
					[:table |
					table
						header: #('Name' 'Value');
						row: 
								{'tall'.
								GtPdfwLayoutExamples new tallCell}]].
	self
		assert: (document asScript execution problems collect: [:each | each class])
				asArray
		equals: {GtPdfwOverfullBox}.
	player := GtPdfwPlayer on: document.
	player runTo: player commands size.
	self assert: player execution isFinished.
	self
		assert: (player execution problems collect: [:each | each class]) asArray
		equals: {GtPdfwOverfullBox}.
	GtPdfwOracle assertedCheckOf: player execution.
	^player
]

{ #category : 'helpers' }
GtPdfwFlowExamples >> run: anExecution toEndOfPageNumber: aPageNumber [
	
	[anExecution isFinished or: 
			[anExecution currentCommand isEndPage
				and: [anExecution target documentWriter pageCount = aPageNumber]]]
			whileFalse: [anExecution step]
]

{ #category : 'examples' }
GtPdfwFlowExamples >> smallBook [
	"WRITER.md §W8.2"
	<gtExample>
	| document |
	document := GtPdfwFlowDocument new.
	document title: 'A small book'.
	document chapter: 'Getting started'
		do: 
			[:flow |
			flow paragraph: 
					[:p |
					p
						text: 'Open ';
						bold: 'Glamorous Toolkit';
						text: ' and evaluate ';
						code: '3 + 4';
						text: '.'].
			flow heading: 'Links' level: 2.
			flow paragraph: 
					[:p |
					p
						link: 'the website' toUri: 'https://gtoolkit.com';
						text: ' or ';
						link: 'the next chapter' toChapter: 2].
			flow code: 'a := 3 + 4.
a printString'.
			flow bulletList: 
					[:list |
					list
						item: 'one';
						item: 'two';
						itemDo: [:item | item paragraph: [:p | p italic: 'three']]].
			flow table: 
					[:table |
					table
						header: #('Name' 'Value');
						row: #('a' '7')].
			flow figure: (GtPdfwRasterImage form: self orangeForm) caption: 'A figure'.
			flow indented: [:inner | inner paragraph: [:p | p text: 'nested']]].
	document chapter: 'Next'
		do: [:flow | flow paragraph: [:p | p italic: 'The end.']].
	self assert: document chapterSource size equals: 2.
	self assert: (document chapterSource chapterAt: 1) blocks size equals: 8.
	self
		assert: ((document chapterSource chapterAt: 1) blocks at: 3) runs last
				target name
		equals: 'chapter-2'.
	^document
]

{ #category : 'examples' }
GtPdfwFlowExamples >> smallBookAsScript [
	"WRITER.md §W9: a flow document's commands collected into a script write the same bytes"
	<gtExample>
	| document script |
	document := self smallBook.
	script := document asScript.
	self assert: script commands first description
		equals: 'page label lower roman'.
	self assert: (script commands select: [:each | each isBeginPage]) size
		equals: 2.
	self assert: script pdfBytes equals: document pdfBytes.
	GtPdfwOracle assertedCheckOf: script execution.
	^script
]

{ #category : 'examples' }
GtPdfwFlowExamples >> smallBookExecution [
	<gtExample>
	| execution writer |
	execution := self smallBook execution.
	writer := execution target documentWriter.
	self assert: execution pageCount equals: 3.
	self assert: execution problems isEmpty.
	self assert: (writer destinationPageIndexOf: 'chapter-2') equals: 3.
	self assert: (self textsOfPage: 1 in: execution)
		equals: #('i' 'Contents' 'Getting started' '1' 'Next' '2').
	self assert: (self textsOfPage: 3 in: execution)
		equals: #('2' 'Next' 'The end.').
	self assert: writer information title equals: 'A small book'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> smallBookWithMutool [
	"Oracle check 5 with mutool on the small book; without mutool it answers not run"
	<gtExample>
	^GtPdfwOracle assertedCheckWithMutoolOf: self smallBookExecution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> smallBookWrittenToFile [
	"WRITER.md §W4.4: writeTo: writes compact mode through a file sink"
	<gtExample>
	| file execution |
	file := FileLocator temp / 'gtpdfw' / 'flow-small-book.pdf'.
	file parent ensureCreateDirectory.
	file ensureDelete.
	execution := self smallBook writeTo: file.
	self assert: file exists.
	self assert: (file binaryReadStreamDo: [:aStream | aStream upToEnd])
		equals: (self smallBook pdfBytesIn: GtPdfwCompactMode new).
	self assert: execution pageCount equals: 3.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> smallBookWrittenToFileWithAMode [
	"WRITER.md §W3.3: writeTo:mode: writes a flow document with the options of the mode, here PDF/A-2b with the header 1.6"
	<gtExample>
	| file execution bytes |
	file := FileLocator temp / 'gtpdfw' / 'flow-small-book-pdfa.pdf'.
	file parent ensureCreateDirectory.
	file ensureDelete.
	execution := self smallBook writeTo: file
				mode: ((GtPdfwCompactMode new withConformance: GtPdfwPdfA2b new)
						withHeaderVersion: '1.6').
	bytes := file binaryReadStreamDo: [:aStream | aStream upToEnd].
	self assert: (bytes first: 8) asString equals: '%PDF-1.6'.
	self assert: (bytes asString includesSubstring: '/OutputIntents').
	self assert: execution pageCount equals: 3.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'helpers' }
GtPdfwFlowExamples >> streamingExecutionOf: aGeneratedChapterSource [
	^GtPdfwExecution
		inMemorySource: ((GtPdfwFlowDocument new)
				chapterSource: aGeneratedChapterSource;
				commands)
		mode: GtPdfwReadableMode new
		recording: GtPdfwNoRecording new
]

{ #category : 'examples' }
GtPdfwFlowExamples >> streamingFiftyChapters [
	"WRITER.md §W14.3 W6 (streaming): 50 chapters of 2 pages, no recording; no chapter built before the current one stays alive"
	<gtExample>
	| source execution writer toc earlier later |
	source := GtPdfwGeneratedChapterSource chapters: 50.
	execution := self streamingExecutionOf: source.
	writer := execution target documentWriter.
	toc := 2.
	self run: execution toEndOfPageNumber: toc + (2 * 10).
	earlier := writer retainedState.
	self run: execution toEndOfPageNumber: toc + (2 * 50).
	later := writer retainedState.
	self
		assertRetainedStateFrom: earlier
		to: later
		chapters: 40
		source: source.
	self assert: source builtCount equals: 50.
	Smalltalk garbageCollect.
	self assert: (source aliveChaptersBefore: 50) equals: 0.
	execution run.
	self assert: execution pageCount equals: toc + 100.
	GtPdfwOracle assertedCheckOf: execution.
	^writer
]

{ #category : 'examples' }
GtPdfwFlowExamples >> streamingFiveChapters [
	"WRITER.md §W14.3 W6 (streaming), the small variant: what the writer keeps grows only by pages, destinations and outline items"
	<gtExample>
	| source execution writer earlier later |
	source := GtPdfwGeneratedChapterSource chapters: 5.
	execution := self streamingExecutionOf: source.
	writer := execution target documentWriter.
	self run: execution toEndOfPageNumber: 1 + 2.
	earlier := writer retainedState.
	self run: execution toEndOfPageNumber: 1 + 10.
	later := writer retainedState.
	self
		assertRetainedStateFrom: earlier
		to: later
		chapters: 4
		source: source.
	execution run.
	self assert: execution pageCount equals: 11.
	GtPdfwOracle assertedCheckOf: execution.
	^writer
]

{ #category : 'examples' }
GtPdfwFlowExamples >> tableOfContentsOverTwoPages [
	"WRITER.md §W8.7: 49 entries on the first page, then 52 per page; each line links to its chapter"
	<gtExample>
	| document execution firstPage secondPage |
	document := GtPdfwFlowDocument new.
	1 to: 60
		do: 
			[:each |
			document chapter: 'Chapter ' , each printString
				do: [:flow | flow paragraph: [:p | p text: 'Text.']]].
	execution := document execution.
	self assert: execution pageCount equals: 62.
	firstPage := execution records detect: [:each | each pageIndex = 1].
	secondPage := execution records detect: [:each | each pageIndex = 2].
	self
		assert: ((firstPage commandRecords collect: [:each | each command])
				select: [:each | each class = GtPdfwLinkCommand]) size
		equals: 49.
	self
		assert: ((secondPage commandRecords collect: [:each | each command])
				select: [:each | each class = GtPdfwLinkCommand]) size
		equals: 11.
	self assert: (self textsOfPage: 2 in: execution) first equals: 'ii'.
	self assert: ((self textsOfPage: 2 in: execution) last: 2)
		equals: #('Chapter 60' '60').
	self assert: execution problems isEmpty.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwFlowExamples >> tableOfContentsPageCounts [
	"EXPECTED-FACTS W6.2"
	<gtExample>
	| contents |
	contents :=
			[:count |
			GtPdfwTableOfContents
				entries: ((1 to: count) collect: 
							[:each |
							GtPdfwTableOfContentsEntry
								title: each printString
								level: 1
								destinationName: 'chapter-' , each printString])
				style: GtPdfwStyle default
				template: GtPdfwPageTemplate a4].
	self assert: GtPdfwPageTemplate a4 frameHeight equals: 7285040 / 10000.
	self assert: (contents value: 1) entriesPerPage equals: 52.
	self assert: (contents value: 1) entriesOnFirstPage equals: 49.
	self assert: (#(1 2 3 49 50 101 102 103 154 155)
				collect: [:each | (contents value: each) pageCount])
		equals: #(1 1 1 1 2 2 3 3 4 4).
	^contents value: 155
]

{ #category : 'helpers' }
GtPdfwFlowExamples >> textsOfPage: anIndex in: anExecution [
	^(((anExecution records detect: [:each | each pageIndex = anIndex])
		commandRecords select: [:each | each command glyphTexts notEmpty])
		collect: [:each | each command glyphRun string]) asArray
]

{ #category : 'examples' }
GtPdfwFlowExamples >> threeChapters [
	"EXPECTED-FACTS W6.3"
	<gtExample>
	| document |
	document := GtPdfwFlowDocument new.
	#('One' 'Two' 'Three') withIndexDo: 
			[:title :index |
			document chapter: title
				do: 
					[:flow |
					flow heading: 'Section ' , index printString , '.1' level: 2.
					flow paragraph: [:p | p text: 'Text.']]].
	self assert: document hasTableOfContents.
	self assert: document tableOfContentsPageCount equals: 1.
	self
		assert: (document commands pendingCommands
				collect: [:each | each description]) asArray
		equals: #('page label lower roman' 'deferred pages 1' 'page label decimal').
	^document
]

{ #category : 'examples' }
GtPdfwFlowExamples >> threeChaptersExecution [
	"EXPECTED-FACTS W6.3: table of contents, outline, labels and destinations"
	<gtExample>
	| execution writer outline |
	execution := self threeChapters execution.
	writer := execution target documentWriter.
	self assert: execution pageCount equals: 4.
	self
		assert: ((1 to: 4) collect: [:each | writer labelTextOfPageIndex: each])
		equals: #('i' '1' '2' '3').
	self assert: ((self objectBytesOf: 1 in: execution)
				includesSubstring: '/PageLabels << /Nums [0 << /S /r >> 1 << /S /D >>] >>').
	self
		assert: (writer destinations collect: 
					[:each |
					
					{each name.
					writer destinationPageIndexOf: each name.
					GtPdfwDescriptionText real: each top}])
		equals: #(#('chapter-1' 2 '785.1969') #('chapter-1/1' 2 '745.1969') #('chapter-2' 3 '785.1969') #('chapter-2/1' 3 '745.1969') #('chapter-3' 4 '785.1969') #('chapter-3/1' 4 '745.1969')).
	outline := writer outline.
	self assert: outline visibleCount equals: 6.
	self assert: (outline roots collect: [:each | each title])
		equals: #('One' 'Two' 'Three').
	self assert: (outline roots
				collect: [:each | each children collect: [:child | child destinationName]])
		equals: #(#('chapter-1/1') #('chapter-2/1') #('chapter-3/1')).
	self assert: (self textsOfPage: 1 in: execution)
		equals: #('i' 'Contents' 'One' '1' 'Two' '2' 'Three' '3').
	self assert: ((2 to: 4)
				collect: [:each | (self textsOfPage: each in: execution) first])
		equals: #('1' '2' '3').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]
