"
I show the Lepiter export: chapters and their order, blocks per snippet, links, problems, the code appendix, figures and the cache.
"
Class {
	#name : 'GtPdfwLepiterExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'helpers' }
GtPdfwLepiterExamples >> addSummaryOfBlocks: aCollection to: lines [
	aCollection do: 
			[:each |
			lines
				add: (self snippetNumberOf: each origin) printString , ' ' , each kindName.
			self addSummaryOfBlocks: each children to: lines]
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> annotationOfAMissingPackage [
	"WRITER.md §W11.4: a package annotation of a package that does not exist is written as its raw label, and is a problem, like a missing class"
	<gtExample>
	| database page export run blocks |
	database := LeDatabase new.
	page := LePage named: 'Missing package'.
	database addPage: page.
	page addSnippet: (LeTextSnippet
				string: 'see {{gtPackage:GtPdfwNoSuchPackage|label=#name}}').
	export := (GtPdfwLepiterExport page: page)
				codeAppendix: false;
				figures: GtPdfwNoFigures new;
				yourself.
	run := export chapterSource newRun.
	blocks := (run chapterAt: 1) blocks.
	self assert: (blocks first runs collect: [:each | each text]) asArray
		equals: #('see ' '#name').
	self
		assert: (run problems collect: [:each | each class name -> each subject])
				asArray
		equals: {#GtPdfwUnresolvedCodeReference -> 'GtPdfwNoSuchPackage'}.
	^run
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> appendixOfAnInheritedMethod [
	"WRITER.md §W11.6: one entry per distinct method: an inherited method named through its subclass and through its class is one entry, under the first name, and both annotations link to it"
	<gtExample>
	| database page run |
	database := LeDatabase new.
	page := LePage named: 'Inherited'.
	database addPage: page.
	page addSnippet: (LeTextSnippet
				string: '{{gtMethod:GtPdfwAnchorUnit>>addMarker:}} and {{gtMethod:GtPdfwFlowUnit>>addMarker:}}').
	run := ((GtPdfwLepiterExport page: page)
				figures: GtPdfwNoFigures new;
				chapterSource) newRun.
	run chapterAt: 1.
	self
		assert: (run appendix references collect: [:each | each name]) asArray
		equals: #('GtPdfwAnchorUnit>>addMarker:').
	self assert: run statistics appendixLinks equals: 2.
	^run
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> buildingAChapterChangesNoLaterExport [
	"WRITER.md §W8.6: each build of the chapters is a run of its own, so chapters built for a view or a player change neither the problems of a later execution nor its code appendix"
	<gtExample>
	| export document expected run |
	export := (GtPdfwLepiterExport
				page: (self fixtures pageTitled: 'Annotations'))
				figures: GtPdfwNoFigures new;
				yourself.
	document := export flowDocument.
	expected := self summaryOfProblems: document execution problems.
	self assert: (expected collect: [:each | each last]) asSet asArray
		equals: #(1).
	(document chapterSource)
		chapterAt: 1;
		chapterAt: 1.
	GtPdfwPlayer on: (document chapterAt: 1).
	self assert: (self summaryOfProblems: document execution problems)
		equals: expected.
	self assert: (document chapterSource chapterAt: 2) blocks isEmpty.
	run := document chapterSource newRun.
	run chapterAt: 1.
	self assert: (run chapterAt: 2) blocks size equals: 17.
	self assert: run statistics appendixLinks equals: 8.
	^run
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> cacheDependsOnTheFrameWidth [
	"WRITER.md §W11.7: a cached figure keeps its natural size in points, so an export with another frame width finds none of the figures cached with A4"
	<gtExample>
	| export letter |
	export := self elementsExport.
	export exportToBytes.
	export template: GtPdfwPageTemplate letter.
	letter := export exportToBytes.
	self assert: (self summaryOfFigures: letter statistics)
		equals: #(#('element' 5 4 0 1 0 0)).
	GtPdfwOracle assertedCheckOf: letter execution.
	self assert: (self summaryOfFigures: export exportToBytes statistics)
		equals: #(#('element' 5 4 0 1 0 4)).
	^export figureCache
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> chapterRunAfterOneChapter [
	"WRITER.md §W8.6: a run keeps the problems of the chapters built in it; a chapter the source builds goes into a run of its own"
	<gtExample>
	| run |
	run := self fixtureExport chapterSource newRun.
	run chapterAt: 2.
	self assert: run problems size equals: 1.
	self assert: (run problems first description
				beginsWith: 'The annotation {{gtTodo').
	run source chapterAt: 2.
	self assert: run problems size equals: 1.
	^run
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> codeReferenceScanRules [
	"WRITER.md §W11.4, §W11.6: the scan says a page names existing code only for an annotation that links to the appendix: not for a labelled or previewed example, nor for a class or method that does not exist; the export's runs agree"
	<gtExample>
	| answers |
	answers := #('{{gtClass:GtPdfwLepiterExport}}' '{{gtClass:GtPdfwNoSuchClass}}' '{{gtMethod:GtPdfwLepiterExport>>flowDocument}}' '{{gtMethod:GtPdfwLepiterExport>>noSuchMethod}}' '{{gtExample:GtPdfwLepiterExamples>>fixtures}}' '{{gtExample:GtPdfwLepiterExamples>>fixtures|label=#database}}' '{{gtExample:GtPdfwLepiterExamples>>fixtures|previewExpanded=true}}' '{{gtExample:GtPdfwLepiterExamples>>noSuchExample}}' '{{gtPackage:GtPdfw-Lepiter}}')
				collect: 
					[:each |
					| database page run |
					database := LeDatabase new.
					page := LePage named: 'Scan'.
					database addPage: page.
					page addSnippet: (LeTextSnippet string: 'see ' , each).
					run := ((GtPdfwLepiterExport page: page)
								figures: GtPdfwNoFigures new;
								chapterSource) newRun.
					run chapterAt: 1.
					self
						assert: (GtPdfwLepiterCodeReferenceScan pages: {page}) namesExistingCode
						equals: run statistics appendixLinks > 0.
					each -> (GtPdfwLepiterCodeReferenceScan pages: {page}) namesExistingCode].
	self assert: (answers collect: [:each | each value])
		equals: #(true false true false true false false false false).
	^answers
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> elementsExport [
	"The page of element snippets alone, with a figure cache"
	<gtExample>
	^(GtPdfwLepiterExport pages: {self fixtures pageTitled: 'Elements'}
		title: 'Elements')
		codeAppendix: false;
		figures: GtPdfwRasterFigures new;
		figureCache: GtPdfwFigureExamples new figureCacheDirectory;
		yourself
]

{ #category : 'facts' }
GtPdfwLepiterExamples >> expectedBlocksPerChapter [
	^
	{#('101 paragraph' '101 indent' '102 paragraph' '103 paragraph' '104 paragraph' '105 paragraph' '105 indent' '106 paragraph' '107 paragraph' '108 paragraph' '109 paragraph' '110 paragraph').
	#('201 paragraph' '202 heading' '202 paragraph' '203 list' '203 list item' '203 paragraph' '203 list item' '203 paragraph' '203 list' '203 list item' '203 paragraph' '203 list item' '203 paragraph' '203 quote' '203 paragraph' '204 paragraph' '204 figure' '205 paragraph' '205 paragraph').
	#('301 table').
	#('401 code' '402 code' '403 code' '404 code' '405 code' '406 code' '407 code').
	#('501 paragraph' '502 paragraph' '502 code' '503 paragraph' '504 paragraph' '504 code' '505 paragraph' '506 paragraph' '506 figure' '507 paragraph' '508 paragraph').
	#('601 code' '602 code' '603 code' '604 code' '605 code' '606 placeholder' '607 placeholder' '608 placeholder' '609 placeholder' '610 paragraph' '611 quote' '611 paragraph' '612 figure').
	#('702 figure' '703 code' '704 code' '704 figure' '705 figure' '706 figure' '707 figure' '708 figure' '709 placeholder').
	#('801 code' '801 figure' '802 figure' '803 figure' '803 figure' '804 placeholder').
	#('901 figure' '902 figure' '903 placeholder' '904 placeholder' '905 placeholder').
	#('1001 paragraph' '1001 indent' '1002 paragraph' '1002 indent' '1003 paragraph' '1003 indent' '1004 paragraph' '1004 indent' '1005 paragraph' '1005 indent' '1006 paragraph' '1007 paragraph').
	#('1101 paragraph' '1102 paragraph').
	#('1201 paragraph').
	#('1301 paragraph')}
]

{ #category : 'facts' }
GtPdfwLepiterExamples >> expectedProblemsWithRasterFigures [
	^
	{
	{'GtPdfwUnsupportedAnnotation'.
	'{{gtTodo'.
	1}.

	{'GtPdfwUnresolvedCodeReference'.
	'GtPdfwNoSuchClass'.
	1}.

	{'GtPdfwUnresolvedCodeReference'.
	'GtPdfwLepiterFixtures>>noSuchMethod'.
	1}.

	{'GtPdfwUnresolvedCodeReference'.
	'GtPdfwFigureExamples>>noSuchExample'.
	2}.

	{'GtPdfwUnsupportedAnnotation'.
	'{{gtChanges:fixture.ombu}}'.
	1}.

	{'GtPdfwUnsupportedAnnotation'.
	'{{gtClass:}}'.
	1}.

	{'GtPdfwUnsupportedSnippet'.
	'LeUnknownSnippet'.
	1}.

	{'GtPdfwUnsupportedSnippet'.
	'LeWordSnippet'.
	1}.

	{'GtPdfwFigureFailed'.
	'ZwAAAAAAAAAAAAAAAAADJA=='.
	1}.

	{'GtPdfwFigureFailed'.
	'ZwAAAAAAAAAAAAAAAAADhw=='.
	1}.

	{'GtPdfwUnsupportedImageFormat'.
	'picture.gif'.
	1}.

	{'GtPdfwUnresolvedPageLink'.
	#('No such page' 'GtPdfw fixtures').
	1}.

	{'GtPdfwPageNotExported'.
	#('gt4pdf Specification' 'gt4pdf Spec').
	1}.

	{'GtPdfwUnresolvedPageLink'.
	#('Anything' 'zzzzzzzzzzzzzzzzzzzzzzzzz').
	1}}
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> exportFailingBeforeItsFirstCommandLeavesNoPartFile [
	"WRITER.md §W4.3: an export that fails after its part file is opened, while it prepares its commands (here the table of contents asks a template that fails), closes and deletes the part file"
	<gtExample>
	| fixtures file export |
	fixtures := self fixtures.
	file := FileLocator temp / 'gtpdfw' / 'failed-export.pdf'.
	file ensureDelete.
	export := (GtPdfwLepiterExport pages: 
					{fixtures pageTitled: 'Links'.
					fixtures pageTitled: 'Tables'}
				title: 'Failing')
				figures: GtPdfwNoFigures new;
				template: GtPdfwExamplesFailingTemplate new;
				yourself.
	self assert: (
			[export exportTo: file.
			'written'] on: Error
					do: [:anError | anError messageText])
		equals: 'The template fails'.
	self assert: (file parent / 'failed-export.pdf.part') exists not.
	self assert: file exists not.
	^file
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> exportToFile [
	"WRITER.md §W11.1: exportTo: writes the file in compact mode; the result knows it"
	<gtExample>
	| file result |
	file := FileLocator temp / 'gtpdfw' / 'w7-tables.pdf'.
	file ensureDelete.
	result := (GtPdfwLepiterExport page: (self fixtures pageTitled: 'Tables'))
				figures: GtPdfwNoFigures new;
				exportTo: file.
	self assert: file exists.
	self assert: result size equals: file size.
	GtPdfwOracle assertedCheckOf: result execution.
	^result
]

{ #category : 'helpers' }
GtPdfwLepiterExamples >> facesOfRuns: aCollectionOfTextRuns [
	^(aCollectionOfTextRuns collect: [:each | each style face postScriptName])
		asArray
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> figureLog [
	"WRITER.md §W11.1: a line with the snippet uid, and the example, before each figure is built"
	<gtExample>
	| file fixtures lines |
	file := FileLocator temp / 'gtpdfw' / 'figure-log-example.txt'.
	file ensureDelete.
	fixtures := self fixtures.
	((GtPdfwLepiterExport pages: {fixtures pageTitled: 'Examples'} title: 'Log')
		figures: GtPdfwRasterFigures new;
		figureLog: (GtPdfwFigureLog file: file);
		yourself) chapterSource
		chapterAt: 1.
	lines := file contents lines.
	self assert: lines size equals: 6.
	self assert: lines first
		equals: ((fixtures pageTitled: 'Examples') children at: 2) uidString
				, ' GtPdfwFigureExamples>>redElement'.
	^file
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> figureLogOfALabelledExample [
	"WRITER.md §W11.1: a labelled example annotation runs its example, so the figure log names it before it runs, as it names a figure's example"
	<gtExample>
	| file fixtures page lines |
	file := FileLocator temp / 'gtpdfw' / 'figure-log-label-example.txt'.
	file ensureDelete.
	fixtures := self fixtures.
	page := fixtures pageTitled: 'Annotations'.
	((GtPdfwLepiterExport page: page)
		figures: GtPdfwRasterFigures new;
		figureLog: (GtPdfwFigureLog file: file);
		yourself) chapterSource
		chapterAt: 1.
	lines := file contents lines.
	self assert: lines asArray
		equals: 
			{(page children at: 5) uidString
				, ' GtPdfwFigureExamples>>fixtureLabelValue'.
			(page children at: 6) uidString , ' GtPdfwFigureExamples>>redElement'}.
	^file
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureAppendix [
	"EXPECTED-FACTS W7.3: one entry per class or method referenced, in the order first referenced"
	<gtExample>
	| run chapter |
	run := self fixtureBlocksPerSnippet.
	chapter := run chapterAt: 14.
	self
		assert: (run appendix references collect: [:each | each name]) asArray
		equals: #('GtPdfwLepiterFixtures' 'GtPdfwExamplesSlideshow' 'GtPdfwLepiterFixtures>>database' 'GtPdfwExamplesSlideshow>>firstSlide:' 'GtPdfwFigureExamples>>fixtureLabelValue').
	self assert: (chapter blocks collect: [:each | each kindName]) asArray
		equals: #('anchor' 'heading' 'code' 'paragraph' 'anchor' 'heading' 'code' 'paragraph' 'anchor' 'heading' 'code' 'anchor' 'heading' 'code' 'anchor' 'heading' 'code').
	self assert: (chapter blocks first: 2) first name
		equals: 'code/GtPdfwLepiterFixtures'.
	self assert: (chapter blocks at: 2) text equals: 'GtPdfwLepiterFixtures'.
	^chapter
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureBlocksPerSnippet [
	"EXPECTED-FACTS W7.2: the blocks of every chapter, depth first, with the number of their snippet; built in one run, as an export builds them"
	<gtExample>
	| run |
	run := self fixtureChapterSource newRun.
	self expectedBlocksPerChapter doWithIndex: 
			[:expected :index |
			self assert: (self summaryOfBlocks: (run chapterAt: index) blocks)
				equals: expected].
	^run
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureChapterSource [
	"WRITER.md §W11.2, §W11.6: page-<uid> destinations, then the Code references chapter"
	<gtExample>
	| source |
	source := self fixtureExport chapterSource.
	self assert: source size equals: 14.
	self assert: (source titleAt: 14) equals: 'Code references'.
	self assert: (source levelAt: 14) equals: 1.
	self assert: (source destinationNameAt: 14) equals: 'code-references'.
	self assert: (source destinationNameAt: 1)
		equals: 'page-67747064-6677-0000-0000-000000000001'.
	self assert: (source destinationNameAt: 12)
		equals: 'page-67747064-6677-0000-0000-000000000012'.
	^source
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureExport [
	"WRITER.md §W11.2: table-of-contents order depth first, then the pages not reached by title; the appendix is on"
	<gtExample>
	| export |
	export := (GtPdfwLepiterExport database: self fixtures database)
				codeAppendix: true;
				figures: GtPdfwRasterFigures new;
				yourself.
	self assert: (export entries collect: [:each | each title -> each level])
				asArray
		equals: 
			{'GtPdfw fixture' -> 1.
			'Text nodes' -> 2.
			'Tables' -> 3.
			'Code blocks' -> 2.
			'Annotations' -> 2.
			'Snippets' -> 2.
			'Examples' -> 3.
			'Elements' -> 3.
			'Pictures' -> 2.
			'Nesting' -> 2.
			'Links' -> 2.
			'Alpha unlisted' -> 1.
			'Zeta unlisted' -> 1}.
	^export
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureExportWithMutool [
	"Oracle check 5 on the fixture export; without mutool it answers not run"
	<gtExample>
	| result |
	result := (self fixtureExport)
				recording: GtPdfwRecordAll new;
				exportToBytes.
	^GtPdfwOracle assertedCheckWithMutoolOf: result execution
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureExportWithRasterFigures [
	"EXPECTED-FACTS W7: the fixture database exported with raster figures, every page recorded; the oracle passes"
	<gtExample>
	| result |
	result := (self fixtureExport)
				recording: GtPdfwRecordAll new;
				exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: result pageCount equals: 16.
	self assert: (self summaryOfProblems: result problems)
		equals: self expectedProblemsWithRasterFigures.
	self assert: (self summaryOfFigures: result statistics)
		equals: #(#('picture' 5 3 0 2 0 0) #('annotation preview' 1 1 0 0 0 0) #('Wardley map' 1 1 0 0 0 0) #('example' 6 6 0 0 0 0) #('element' 5 4 0 1 0 0)).
	self assert: (result statistics linkCounts collect: [:each | each value])
				asArray
		equals: #(13 0 8 3).
	self assert: (result chapters collect: [:each | each title -> each level])
				asArray
		equals: (self fixtureExport entries
				collect: [:each | each title -> each level]) asArray.
	self assert: (result chapters collect: [:each | each firstPage]) asArray
		equals: #(2 3 4 5 6 7 8 10 11 12 13 14 15).
	self assert: result chapters last lastPage equals: 15.
	(FileLocator temp / 'gtpdfw' / 'w7-fixture.pdf')
		ensureDelete;
		binaryWriteStreamDo: [:aStream | aStream nextPutAll: result bytes].
	^result
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureExportWithVectorFigures [
	"EXPECTED-FACTS W8: the fixture database exported with vector figures; the Wardley map falls back to raster; the commands of every form come from their snippet; the oracle passes"
	<gtExample>
	| result expectedProblems formCommands |
	result := (self fixtureExport)
				figures: GtPdfwVectorFigures new;
				recording: GtPdfwRecordAll new;
				exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: result pageCount equals: 16.
	self assert: (self summaryOfFigures: result statistics)
		equals: #(#('picture' 5 3 0 2 0 0) #('annotation preview' 1 0 1 0 0 0) #('Wardley map' 1 1 0 0 0 0) #('example' 6 0 6 0 0 0) #('element' 5 0 4 1 0 0)).
	expectedProblems := self expectedProblemsWithRasterFigures
				asOrderedCollection.
	expectedProblems
		add: #('GtPdfwFigureRasterFallback' 'ZwAAAAAAAAAAAAAAAAACZA==' 1)
		beforeIndex: 9.
	self assert: (self summaryOfProblems: result problems)
		equals: expectedProblems asArray.
	self
		assert: (result problems
				detect: [:each | each subject = 'ZwAAAAAAAAAAAAAAAAACZA==']) feature
		equals: 'a linear gradient'.
	formCommands := (result execution records
				flatCollect: [:each | each formRecords])
					flatCollect: [:each | each commandRecords].
	self assert: formCommands notEmpty.
	self
		assert: (formCommands collect: [:each | each command origin class]) asSet
				asArray
		equals: {GtPdfwLepiterSnippetOrigin}.
	(FileLocator temp / 'gtpdfw' / 'w8-fixture.pdf')
		ensureDelete;
		binaryWriteStreamDo: [:aStream | aStream nextPutAll: result bytes].
	^result
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureExportWithVectorFiguresAndMutool [
	"Check 5 on the fixture export with vector figures; without mutool it is not run"
	<gtExample>
	^GtPdfwOracle
		assertedCheckWithMutoolOf: self fixtureExportWithVectorFigures execution
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureExportWithoutFigures [
	"WRITER.md §W11.1: with GtPdfwNoFigures every figure is a placeholder and labelled examples are not run"
	<gtExample>
	| export result |
	export := (self fixtureExport)
				figures: GtPdfwNoFigures new;
				yourself.
	result := export exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: (self summaryOfProblems: result problems)
		equals: (self expectedProblemsWithRasterFigures reject: 
					[:each |
					#('GtPdfwFigureFailed' 'GtPdfwUnsupportedImageFormat')
						includes: each first]).
	self
		assert: (result problems allSatisfy: 
					[:each |
					(each originSummary description beginsWith: 'page "')
						and: [(each originSummary description includesSubstring: 'line') not]]).
	self assert: (self summaryOfFigures: result statistics)
		equals: #(#('picture' 5 0 0 0 5 0) #('annotation preview' 1 0 0 0 1 0) #('Wardley map' 1 0 0 0 1 0) #('example' 6 0 0 0 6 0) #('element' 4 0 0 0 4 0)).
	self assert: (self
				textsOfRuns: ((export chapterSource chapterAt: 5) blocks at: 7) runs)
		equals: #('GtPdfwFigureExamples>>fixtureLabelValue' ' ' '#printString' ' ' 'GtPdfwFigureExamples>>noSuchExample').
	^result
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtureRuns [
	"EXPECTED-FACTS W7.2: the runs of text nodes, annotations and links"
	<gtExample>
	| source textNodes annotations links |
	source := self fixtureChapterSource.
	textNodes := (source chapterAt: 2) blocks.
	self assert: (self textsOfRuns: textNodes first runs)
		equals: #('Plain, ' 'bold' ', ' 'italic' ', ' 'bold and ' 'both' ', ' 'code' ', ' 'a label' ', ' 'https://lepiter.io/' ' and ' 'Tables' '.').
	self assert: (self facesOfRuns: (textNodes first runs first: 9))
		equals: #('SourceSansPro-Regular' 'SourceSansPro-Bold' 'SourceSansPro-Regular' 'SourceSansPro-Italic' 'SourceSansPro-Regular' 'SourceSansPro-Bold' 'SourceSansPro-BoldItalic' 'SourceSansPro-Regular' 'SourceCodePro-Regular').
	self assert: (textNodes first runs at: 11) target description
		equals: 'to uri https://gtoolkit.com/'.
	self assert: (textNodes first runs at: 13) target description
		equals: 'to uri https://lepiter.io/'.
	self assert: (textNodes first runs at: 15) target description
		equals: 'to destination "page-67747064-6677-0000-0000-000000000003"'.
	self assert: (textNodes at: 2) text equals: 'A header'.
	self assert: (textNodes at: 3) text
		equals: 'A paragraph after the header.' , (String with: Character lf)
				, 'Its second line.'.
	self assert: (textNodes at: 5) kind start equals: 3.
	annotations := (source chapterAt: 5) blocks.
	self assert: (self textsOfRuns: annotations first runs)
		equals: #('GtPdfwLepiterFixtures' ' ' 'GtPdfwLepiterFixtures' ' ' 'Fixtures' ' ' 'GtPdfwNoSuchClass').
	self assert: (self textsOfRuns: (annotations at: 4) runs)
		equals: #('GtPdfwLepiterFixtures>>database' ' ' 'database' ' ' 'GtPdfwLepiterFixtures>>noSuchMethod').
	self assert: (self textsOfRuns: (annotations at: 7) runs)
		equals: #('GtPdfwFigureExamples>>fixtureLabelValue' ' ' '42' ' ' 'GtPdfwFigureExamples>>noSuchExample').
	self assert: (self textsOfRuns: (annotations at: 10) runs)
		equals: #('GtPdfw-Lepiter' ' ' 'gtExample' ' ' 'fixture' ' ' 'Later').
	self assert: (self facesOfRuns: (annotations at: 10) runs) last
		equals: 'SourceSansPro-Italic'.
	links := (source chapterAt: 11) blocks.
	self assert: (self textsOfRuns: links first runs)
		equals: #('Text nodes' ', ' 'the tables' ' and ' 'No such page' '.').
	self assert: (links first runs at: 5) style color equals: (Color gray: 0.4).
	self assert: (self textsOfRuns: links second runs)
		equals: #('gt4pdf Specification' ' and ' 'Anything' '.').
	^source
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> fixtures [
	<gtExample>
	| fixtures |
	fixtures := GtPdfwLepiterFixtures new.
	self assert: fixtures database pageCount equals: 13.
	self assert: fixtures database tableOfContents title
		equals: 'GtPdfw fixture'.
	self assert: fixtures pictureFile exists.
	^fixtures
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> highlightedPharoSnippet [
	"WRITER.md §W14.3 (W7): in a highlighted Pharo snippet, self and a literal are not black"
	<gtExample>
	| block runs selfRun literalRun |
	block := (self fixtureChapterSource chapterAt: 6) blocks first.
	runs := block lines first.
	selfRun := runs detect: [:each | each text = 'self'].
	literalRun := runs detect: [:each | each text = '42'].
	self assert: selfRun style color ~= Color black.
	self assert: literalRun style color ~= Color black.
	self assert: (runs
				allSatisfy: [:each | each style face familyName = 'Source Code Pro']).
	^block
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> inlineCodeWithDoubleBackticks [
	"WRITER.md §W11.4: inline code between two backticks may hold a backtick; both delimiters are removed"
	<gtExample>
	| database page export runs |
	database := LeDatabase new.
	page := LePage named: 'Inline code'.
	database addPage: page.
	page addSnippet: (LeTextSnippet string: 'see ``a`b`` and `c`').
	export := (GtPdfwLepiterExport page: page)
				codeAppendix: false;
				figures: GtPdfwNoFigures new;
				yourself.
	runs := (export chapterSource chapterAt: 1) blocks first runs.
	self assert: (runs collect: [:each | each text]) asArray
		equals: #('see ' 'a`b' ' and ' 'c').
	^runs
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> lineOfOnlyAnImage [
	"WRITER.md §W11.4: a plain line that holds only an image adds no empty line to its paragraph; a list item that holds only an image keeps its item, so the numbering does not change; the figure (here its placeholder) comes after the block"
	<gtExample>
	| database page export blocks listBlocks |
	database := LeDatabase new.
	page := LePage named: 'Image line'.
	database addPage: page.
	page addSnippet: (LeTextSnippet
				string: 'before' , (String with: Character cr) , '![](missing.png)'
						, (String with: Character cr) , 'text after image').
	page addSnippet: (LeTextSnippet
				string: '1. one' , (String with: Character cr) , '2. ![](missing.png)'
						, (String with: Character cr) , '3. three').
	export := (GtPdfwLepiterExport page: page)
				codeAppendix: false;
				figures: GtPdfwNoFigures new;
				yourself.
	blocks := (export chapterSource chapterAt: 1) blocks.
	self assert: ((blocks first: 2) collect: [:each | each text]) asArray
		equals: 
			{'before' , (String with: Character lf) , 'text after image'.
			'Figure not exported'}.
	listBlocks := blocks allButFirst: 2.
	self assert: (listBlocks collect: [:each | each kindName]) asArray
		equals: #('list' 'placeholder').
	self
		assert: (listBlocks first items
				collect: [:each | (each blocks collect: [:block | block text]) asArray])
					asArray
		equals: #(#('one') #('') #('three')).
	^blocks
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> memoryMeasured [
	"WRITER.md §W11.9: with measuringMemory the result has a sample before the export, before each chapter and after it"
	<gtExample>
	| result |
	result := (GtPdfwLepiterExport
				page: (self fixtures pageTitled: 'Annotations'))
				figures: GtPdfwNoFigures new;
				measuringMemory: true;
				exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: (result memory samples collect: [:each | each label]) asArray
		equals: #('before the export' 'before chapter 1' 'before chapter 2' 'after the export').
	self assert: (result memory samples
				allSatisfy: [:each | each oldSpace > each freeOldSpace]).
	^result memory
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> originChain [
	"WRITER.md §W11.3: command, block, snippet and page are one step each; the command's origin is the block's, the block's origin is the snippet's"
	<gtExample>
	| result record command origin snippetOrigin |
	result := (GtPdfwLepiterExport page: (self fixtures pageTitled: 'Tables'))
				figures: GtPdfwNoFigures new;
				recording: GtPdfwRecordAll new;
				exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	record := result records detect: [:each | each pageIndex = 1].
	command := (record commandRecords
				detect: [:each | each command glyphTexts asArray = #('a')]) command.
	origin := command origin.
	self assert: origin class equals: GtPdfwBlockOrigin.
	self assert: origin block kindName equals: 'table'.
	snippetOrigin := origin block origin.
	self assert: snippetOrigin class equals: GtPdfwLepiterSnippetOrigin.
	self assert: snippetOrigin snippet uidString
		equals: ((self fixtures pageTitled: 'Tables') children at: 1) uidString.
	self assert: snippetOrigin page title equals: 'Tables'.
	self assert: origin summary pageTitle equals: 'Tables'.
	self assert: origin summary snippetUid
		equals: snippetOrigin snippet uidString.
	self assert: origin summary kind equals: 'table'.
	self assert: (origin description beginsWith: 'page "Tables", snippet ').
	self assert: (origin chainEntries collect: [:each | each first]) asArray
		equals: #('origin' 'block' 'snippet' 'page').
	self assert: (origin chainEntries collect: [:each | each last]) asArray
		equals: 
			{origin.
			origin block.
			snippetOrigin snippet.
			snippetOrigin page}.
	^origin
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> originSummaryOfABookSnippet [
	"WRITER.md §W13: the summary of a snippet of a registered database finds the snippet and its page by their uids"
	<gtExample>
	| database page snippet summary |
	database := GtPdfwBookExamples new bookDatabase.
	page := database pageNamed: 'Glamorous Toolkit'.
	snippet := page children first.
	summary := (GtPdfwLepiterSnippetOrigin snippet: snippet page: page)
				summary.
	self
		assert: (LeDatabasesRegistry defaultLogicalDatabase
				snippetWithUID: (LeUID new uidString: summary snippetUid)) == snippet.
	self
		assert: (LeDatabasesRegistry defaultLogicalDatabase
				pageWithID: (UUID fromString: summary pageUid)
				ifAbsent: [database]) == page.
	^summary
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> pageExport [
	"WRITER.md §W11.1: page: gives one chapter, the code appendix after it when the page names existing code, and no table of contents"
	<gtExample>
	| export result |
	export := (GtPdfwLepiterExport
				page: (self fixtures pageTitled: 'Annotations'))
				figures: GtPdfwNoFigures new;
				yourself.
	self assert: export hasCodeAppendix.
	self assert: export flowDocument chapterSource size equals: 2.
	self assert: export flowDocument hasTableOfContents not.
	result := export exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: (result chapters collect: [:each | each title]) asArray
		equals: #('Annotations').
	self assert: result statistics appendixLinks equals: 8.
	^result
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> pageWithAGitHubSnippetExport [
	"WRITER.md §W11.4, §W11.6: a GitHub snippet, whose visit selector TLeModelVisitor lacks, is a placeholder also when the appendix is on and the page names existing code"
	<gtExample>
	| database page export result |
	database := LeDatabase new.
	page := LePage named: 'GitHub'.
	database addPage: page.
	page
		addSnippet: (LeTextSnippet string: 'see {{gtClass:GtPdfwLepiterExport}}').
	page addSnippet: LeGitHubIssueSnippet new.
	export := (GtPdfwLepiterExport page: page)
				figures: GtPdfwNoFigures new;
				yourself.
	result := export exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: (result chapters collect: [:each | each title]) asArray
		equals: #('GitHub').
	self assert: result statistics appendixLinks equals: 1.
	self
		assert: (result problems collect: [:each | each class name -> each subject])
				asArray
		equals: {#GtPdfwUnsupportedSnippet -> #LeGitHubIssueSnippet}.
	^result
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> pageWithoutCodeReferencesExport [
	"WRITER.md §W11.1, §W11.6: one page that names no existing code is one chapter, without table of contents and without appendix"
	<gtExample>
	| export result |
	export := (GtPdfwLepiterExport page: (self fixtures pageTitled: 'Tables'))
				figures: GtPdfwNoFigures new;
				yourself.
	self assert: export hasCodeAppendix not.
	self assert: export flowDocument chapterSource size equals: 1.
	self assert: export flowDocument hasTableOfContents not.
	result := export exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: result pageCount equals: 1.
	self assert: (result chapters collect: [:each | each title]) asArray
		equals: #('Tables').
	self assert: result statistics appendixLinks equals: 0.
	^result
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> pagesWithoutCodeReferencesExport [
	"WRITER.md §W11.1, §W11.6: two pages that name no existing code have a table of contents and no appendix, although the appendix is wanted"
	<gtExample>
	| fixtures export result |
	fixtures := self fixtures.
	export := (GtPdfwLepiterExport pages: 
					{fixtures pageTitled: 'Tables'.
					fixtures pageTitled: 'Text nodes'}
				title: 'Two pages')
				figures: GtPdfwNoFigures new;
				yourself.
	self assert: export wantsCodeAppendix.
	self assert: export hasCodeAppendix not.
	self assert: export flowDocument chapterSource size equals: 2.
	self assert: export flowDocument hasTableOfContents.
	result := export exportToBytes.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: (result chapters collect: [:each | each title]) asArray
		equals: #('Tables' 'Text nodes').
	self assert: result statistics appendixLinks equals: 0.
	^result
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> publicLinkExport [
	"WRITER.md §W11.5: with a public base URL, a page of the database that is not exported is linked to its file name, with an arrow"
	<gtExample>
	| fixtures export source run |
	fixtures := self fixtures.
	export := (GtPdfwLepiterExport pages: {fixtures pageTitled: 'Links'}
				title: 'Links')
				figures: GtPdfwNoFigures new;
				publicBaseUrl: 'https://example.org/book/';
				yourself.
	source := export chapterSource newRun.
	run := (source chapterAt: 1) blocks first runs first.
	self assert: run text
		equals: 'Text nodes ' , (String with: (Character value: 16r2197)).
	self assert: (run target description
				beginsWith: 'to uri https://example.org/book/text-nodes-').
	self assert: run runs last style face postScriptName
		equals: 'SourceCodePro-Regular'.
	self assert: source statistics publicLinks equals: 2.
	self assert: source statistics unresolvedLinks equals: 3.
	export publicBaseUrl: ''.
	self assert: export publicUrl description equals: 'no public URL'.
	^source
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> secondExportReadsTheFigureCache [
	"WRITER.md §W11.7: the second export takes every figure but the failed one from the cache and writes the same bytes; answers the cache both exports used"
	<gtExample>
	| export first second |
	export := self elementsExport.
	first := export exportToBytes.
	second := export exportToBytes.
	self assert: (self summaryOfFigures: first statistics)
		equals: #(#('element' 5 4 0 1 0 0)).
	self assert: (self summaryOfFigures: second statistics)
		equals: #(#('element' 5 4 0 1 0 4)).
	self assert: second bytes equals: first bytes.
	GtPdfwOracle assertedCheckOf: second execution.
	self assert: (self summaryOfProblems: second problems)
		equals: (self summaryOfProblems: first problems).
	^export figureCache
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> skippedFigures [
	"WRITER.md §W11.1: skipped snippets and examples give Figure skipped and run nothing"
	<gtExample>
	| fixtures export source |
	fixtures := self fixtures.
	export := (GtPdfwLepiterExport pages: 
					{fixtures pageTitled: 'Elements'.
					fixtures pageTitled: 'Examples'}
				title: 'Skipped')
				figures: GtPdfwRasterFigures new;
				skippedSnippets: 
						{((fixtures pageTitled: 'Elements') children at: 4) uidString};
				skippedExamples: #('GtPdfwFigureExamples>>redElement');
				yourself.
	source := export chapterSource newRun.
	self assert: (source chapterAt: 1) blocks last text
		equals: 'Figure skipped'.
	self
		assert: (((source chapterAt: 2) blocks
				select: [:each | each kindName = 'placeholder'])
					collect: [:each | each text]) asArray
		equals: #('Figure skipped' 'Figure skipped' 'Figure skipped' 'Figure skipped' 'Figure skipped' 'Figure skipped' 'Figure failed: the example GtPdfwFigureExamples>>noSuchExample does not exist').
	self assert: (self summaryOfFigures: source statistics)
		equals: #(#('element' 5 4 0 0 1 0) #('example' 6 0 0 0 6 0)).
	^source
]

{ #category : 'helpers' }
GtPdfwLepiterExamples >> snippetNumberOf: anOrigin [
	"The fixtures number their snippets in the last two bytes of the uid"
	| bytes |
	bytes := anOrigin snippet uid uidString base64Decoded.
	^(bytes at: 15) * 256 + (bytes at: 16)
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> snippetOriginOfABlock [
	"WRITER.md §W11.3: a block made from a snippet has the snippet's origin, which leads to the snippet and its page"
	<gtExample>
	| page origin |
	page := self fixtures pageTitled: 'Tables'.
	origin := GtPdfwLepiterSnippetOrigin snippet: page children first
				page: page.
	self assert: origin summary kind equals: 'snippet'.
	self assert: origin summary snippetUid
		equals: page children first uidString.
	self assert: origin description
		equals: 'page "Tables", snippet ' , page children first uidString.
	self assert: (origin chainEntries collect: [:each | each first]) asArray
		equals: #('origin' 'snippet' 'page').
	^origin
]

{ #category : 'helpers' }
GtPdfwLepiterExamples >> summaryOfBlocks: aCollection [
	"Depth first: '<snippet number> <block kind>'; every block of a page's chapter comes from a snippet"
	| lines |
	lines := OrderedCollection new.
	self addSummaryOfBlocks: aCollection to: lines.
	^lines asArray
]

{ #category : 'helpers' }
GtPdfwLepiterExamples >> summaryOfFigures: aStatistics [
	"Per kind: count, raster, vector, failed, skipped, cached"
	^(aStatistics figureCounts collect: 
			[:each |
			
			{each kind.
			each count.
			each raster.
			each vector.
			each failed.
			each skipped.
			each cached}])
		asArray
]

{ #category : 'helpers' }
GtPdfwLepiterExamples >> summaryOfProblems: aCollection [
	^(aCollection collect: 
			[:each |
			
			{each class name asString.
			each subject.
			each count}])
		asArray
]

{ #category : 'helpers' }
GtPdfwLepiterExamples >> textsOfRuns: aCollection [
	^(aCollection collect: [:each | each text]) asArray
]

{ #category : 'examples' }
GtPdfwLepiterExamples >> unparsedBlockQuotesExport [
	"WRITER.md §W11.4: Lepiter parses the text of a block quote only in a database; the export parses it itself, so an empty quote is an empty quote block and a quote's annotation links to the appendix"
	<gtExample>
	| page export run blocks |
	page := LePage named: 'Quotes'.
	page addSnippet: LeBlockQuoteSnippet new.
	page addSnippet: (LeBlockQuoteSnippet
				string: 'see {{gtClass:GtPdfwLepiterExport}}').
	self assert: page children first ast isNil.
	export := (GtPdfwLepiterExport page: page)
				figures: GtPdfwNoFigures new;
				yourself.
	run := export chapterSource newRun.
	blocks := (run chapterAt: 1) blocks.
	self assert: (blocks collect: [:each | each kindName]) asArray
		equals: #('quote' 'quote').
	self assert: blocks first children isEmpty.
	self assert: (blocks last children collect: [:each | each text]) asArray
		equals: #('see GtPdfwLepiterExport').
	self
		assert: (run appendix references collect: [:each | each name]) asArray
		equals: #('GtPdfwLepiterExport').
	^run
]
