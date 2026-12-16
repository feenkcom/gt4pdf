"
I export a Lepiter page, a list of pages or a whole database as a PDF book: I hold the settings and build a flow document whose chapters are made on demand.
"
Class {
	#name : 'GtPdfwLepiterExport',
	#superclass : 'Object',
	#instVars : [
		'entries',
		'title',
		'style',
		'template',
		'figures',
		'figureCache',
		'publicUrl',
		'codeAppendix',
		'skippedExamples',
		'skippedSnippets',
		'figureLog',
		'measuringMemory',
		'recording',
		'mode'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'ordering' }
GtPdfwLepiterExport class >> addNode: aTableOfContentsNode depth: anInteger to: entries reached: reached [
	"WRITER.md §W11.2: depth first, skipping the rest node and its children; a page appears once"
	| page |
	aTableOfContentsNode isToCNode ifFalse: [^self].
	page := aTableOfContentsNode page.
	(page isNil or: [reached includes: page])
		ifFalse: 
			[reached add: page.
			entries add: (GtPdfwLepiterPageEntry page: page level: anInteger)].
	aTableOfContentsNode children do: 
			[:each |
			self
				addNode: each
				depth: anInteger + 1
				to: entries
				reached: reached]
]

{ #category : 'instance creation' }
GtPdfwLepiterExport class >> database: aLeDatabase [
	"WRITER.md §W11.2: the pages in table-of-contents order, then the others by title"
	^self new
		setEntries: (self entriesOfDatabase: aLeDatabase)
		title: aLeDatabase databaseName
		codeAppendix: false
]

{ #category : 'ordering' }
GtPdfwLepiterExport class >> entriesOfDatabase: aLeDatabase [
	| entries reached |
	entries := OrderedCollection new.
	reached := IdentitySet new.
	aLeDatabase tableOfContentsNodes do: 
			[:each |
			self
				addNode: each
				depth: 1
				to: entries
				reached: reached].
	((aLeDatabase pages reject: [:each | reached includes: each])
		asSortedCollection: [:a :b | self title: a title precedes: b title])
			do: [:each | entries add: (GtPdfwLepiterPageEntry page: each level: 1)].
	^entries asArray
]

{ #category : 'instance creation' }
GtPdfwLepiterExport class >> gtBook [
	"WRITER.md §W15.9: the settings of the whole Glamorous Toolkit Book export; it answers the export and runs nothing"
	^(self database: (LeDatabasesRegistry defaultLogicalDatabase
				databaseNamed: 'Glamorous Toolkit Book'))
		figures: GtPdfwVectorFigures new;
		figureCache: (GtPdfwFigureCache
					directory: FileLocator temp / 'gtpdfw' / 'figures');
		publicBaseUrl: 'https://book.gtoolkit.com/';
		measuringMemory: true;
		figureLog: (GtPdfwFigureLog
					file: FileLocator temp / 'gtpdfw' / 'gt-book-figures.log');
		skippedExamples: #('PatternScripterExamples>>moldableDataWrapperWrappedGitHubOrganizationDataScript');
		yourself
]

{ #category : 'instance creation' }
GtPdfwLepiterExport class >> page: aLePage [
	"WRITER.md §W11.1: one chapter"
	^self new
		setEntries: {GtPdfwLepiterPageEntry page: aLePage level: 1}
		title: aLePage title
		codeAppendix: true
]

{ #category : 'instance creation' }
GtPdfwLepiterExport class >> pages: aCollection title: aString [
	"WRITER.md §W11.1: one chapter per page, in the given order"
	^self new
		setEntries: (aCollection asArray
				collect: [:each | GtPdfwLepiterPageEntry page: each level: 1])
		title: aString
		codeAppendix: true
]

{ #category : 'ordering' }
GtPdfwLepiterExport class >> title: aString precedes: anotherString [
	"Titles are ordered by code point, not by the image's string comparison"
	1 to: (aString size min: anotherString size)
		do: 
			[:index |
			| a b |
			a := (aString at: index) asInteger.
			b := (anotherString at: index) asInteger.
			a = b ifFalse: [^a < b]].
	^aString size <= anotherString size
]

{ #category : 'building' }
GtPdfwLepiterExport >> chapterSource [
	"The chapters of this export; each export builds them in a run of its own"
	^GtPdfwLepiterChapterSource export: self
]

{ #category : 'settings' }
GtPdfwLepiterExport >> codeAppendix: aBoolean [
	codeAppendix := aBoolean
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> entries [
	^entries
]

{ #category : 'exporting' }
GtPdfwLepiterExport >> exportTo: aFileReference [
	^self exportWith: (GtPdfwFileSink on: aFileReference mode: mode)
		output: [:anExecution | GtPdfwLepiterFileOutput file: aFileReference]
]

{ #category : 'exporting' }
GtPdfwLepiterExport >> exportToBytes [
	^self exportWith: (GtPdfwMemorySink mode: mode)
		output: [:anExecution | GtPdfwLepiterBytesOutput bytes: anExecution bytes]
]

{ #category : 'exporting' }
GtPdfwLepiterExport >> exportWith: aByteSink output: anOutputBlock [
	| memory |
	memory := self newMemoryMeasurement.
	memory sample: 'before the export'.
	^aByteSink abandonIfCurtailed: 
			[| commands execution milliseconds |
			commands := self flowDocument commandSource.
			commands chapterRun memory: memory.
			execution := GtPdfwExecution
						source: commands
						sink: aByteSink
						recording: recording.
			milliseconds := Time millisecondsToRun: [execution run].
			memory sample: 'after the export'.
			GtPdfwLepiterExportResult
				output: (anOutputBlock value: execution)
				execution: execution
				chapterRun: commands chapterRun
				totalTime: (Duration milliSeconds: milliseconds)
				memory: memory]
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> figureCache [
	^figureCache
]

{ #category : 'settings' }
GtPdfwLepiterExport >> figureCache: aFigureCacheOrNoFigureCache [
	figureCache := aFigureCacheOrNoFigureCache
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> figureLog [
	^figureLog
]

{ #category : 'settings' }
GtPdfwLepiterExport >> figureLog: aFigureLogOrNoFigureLog [
	figureLog := aFigureLogOrNoFigureLog
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> figures [
	^figures
]

{ #category : 'settings' }
GtPdfwLepiterExport >> figures: aFigurePolicy [
	figures := aFigurePolicy
]

{ #category : 'building' }
GtPdfwLepiterExport >> flowDocument [
	"WRITER.md §W11.1: the flow document, before anything is built; a table of contents only for more than one page"
	^(GtPdfwFlowDocument
		style: style
		template: template
		chapterSource: self chapterSource)
		title: title;
		tableOfContents: entries size > 1;
		yourself
]

{ #category : 'views' }
GtPdfwLepiterExport >> gtChaptersFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Chapters';
		question: 'Which Lepiter pages become chapters, in which order and at which level?';
		priority: 10;
		items: [entries];
		column: 'Index'
			text: [:each :index | index]
			width: 50;
		column: 'Level'
			text: [:each | each level]
			width: 50;
		column: 'Title' text: [:each | each title];
		send: [:each | each page]
]

{ #category : 'views' }
GtPdfwLepiterExport >> gtSettingsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Settings';
		question: 'With which settings is this export written?';
		priority: 20;
		items: 
				[
				{'title' -> title.
				'style' -> style.
				'template' -> template.
				'figures' -> figures.
				'figure cache' -> figureCache.
				'public base URL' -> publicUrl.
				'code appendix' -> codeAppendix.
				'skipped examples' -> skippedExamples.
				'skipped snippets' -> skippedSnippets.
				'figure log' -> figureLog.
				'measuring memory' -> measuringMemory.
				'recording' -> recording.
				'mode' -> mode}];
		column: 'Setting'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> hasCodeAppendix [
	"WRITER.md §W11.6: the appendix is a chapter only when it is wanted and an annotation of the pages names a class or method that exists"
	^codeAppendix and: 
			[(GtPdfwLepiterCodeReferenceScan
				pages: (entries collect: [:each | each page])) namesExistingCode]
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> isMeasuringMemory [
	^measuringMemory
]

{ #category : 'settings' }
GtPdfwLepiterExport >> measuringMemory: aBoolean [
	measuringMemory := aBoolean
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> mode [
	^mode
]

{ #category : 'settings' }
GtPdfwLepiterExport >> mode: aWriteMode [
	"WRITER.md §W11.1: compact by default; a mode with options (a deflater, PDF/A) writes the export with them"
	mode := aWriteMode
]

{ #category : 'building' }
GtPdfwLepiterExport >> newMemoryMeasurement [
	"WRITER.md §W11.9: the memory statistics of one export"
	^measuringMemory
		ifTrue: [GtPdfwMemoryMeasurement new]
		ifFalse: [GtPdfwNoMemoryMeasurement new]
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> pointsPerPixel [
	"WRITER.md §W11.7: figures are 600 logical pixels wide for the frame width"
	^template frameWidth / 600
]

{ #category : 'printing' }
GtPdfwLepiterExport >> printOn: aStream [
	aStream
		nextPutAll: 'Lepiter export ';
		nextPutAll: (GtPdfwDescriptionText quoted: title);
		nextPutAll: ', ';
		print: entries size;
		nextPutAll: ' pages'
]

{ #category : 'settings' }
GtPdfwLepiterExport >> publicBaseUrl: aString [
	"WRITER.md §W11.1: the base URL of the public pages; an empty string means none"
	publicUrl := aString isEmpty
				ifTrue: [GtPdfwNoPublicUrl new]
				ifFalse: [GtPdfwPublicUrl baseUrl: aString]
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> publicUrl [
	^publicUrl
]

{ #category : 'settings' }
GtPdfwLepiterExport >> publicUrl: aPublicUrlOrNoPublicUrl [
	publicUrl := aPublicUrlOrNoPublicUrl
]

{ #category : 'settings' }
GtPdfwLepiterExport >> recording: aRecordingPolicy [
	recording := aRecordingPolicy
]

{ #category : 'initialization' }
GtPdfwLepiterExport >> setEntries: anArray title: aString codeAppendix: aBoolean [
	entries := anArray.
	title := aString.
	codeAppendix := aBoolean.
	style := GtPdfwStyle default.
	template := GtPdfwPageTemplate a4.
	figures := GtPdfwVectorFigures new.
	figureCache := GtPdfwNoFigureCache new.
	publicUrl := GtPdfwNoPublicUrl new.
	skippedExamples := #().
	skippedSnippets := #().
	figureLog := GtPdfwNoFigureLog new.
	measuringMemory := false.
	recording := GtPdfwNoRecording new.
	mode := GtPdfwCompactMode new
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> skippedExamples [
	^skippedExamples
]

{ #category : 'settings' }
GtPdfwLepiterExport >> skippedExamples: aCollectionOfStrings [
	"'Class>>selector' strings of examples never executed"
	skippedExamples := aCollectionOfStrings asArray
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> skippedSnippets [
	^skippedSnippets
]

{ #category : 'settings' }
GtPdfwLepiterExport >> skippedSnippets: aCollectionOfStrings [
	"Uid strings of the snippets whose figures are skipped"
	skippedSnippets := aCollectionOfStrings asArray
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> style [
	^style
]

{ #category : 'settings' }
GtPdfwLepiterExport >> style: aStyle [
	style := aStyle
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> template [
	^template
]

{ #category : 'settings' }
GtPdfwLepiterExport >> template: aPageTemplate [
	template := aPageTemplate
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> title [
	^title
]

{ #category : 'accessing' }
GtPdfwLepiterExport >> wantsCodeAppendix [
	^codeAppendix
]
