"
I show examples on the Glamorous Toolkit Book: the export of its first twenty short pages without figures, and the settings of the whole-book export, which no example runs.
"
Class {
	#name : 'GtPdfwBookExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'helpers' }
GtPdfwBookExamples >> bookDatabase [
	^LeDatabasesRegistry defaultLogicalDatabase
		databaseNamed: 'Glamorous Toolkit Book'
]

{ #category : 'facts' }
GtPdfwBookExamples >> expectedFirstTwentyTitles [
	^#('Glamorous Toolkit' 'About this book' 'What is Glamorous Toolkit?' 'Get started' 'A short history of Glamorous Toolkit' 'Engage with the community and contribute' 'About this version of Glamorous Toolkit' 'A tour of the environment' 'GT in 7'' videos' 'Getting started with GT in 7''' 'Exploring the GitHub REST API in 7''' 'Inspecting objects with contextual views in 7''' 'Understanding Lepiter in 7''' 'How to find stuff in GT in 7''' 'Smalltalk syntax in 7''' 'How to set up a GT GitHub repo in 7''' 'Lepiter: a single starting point for scripting, linking and documenting' 'Handling objects through contextual views' 'Managing code with Coder' 'Searching for code, documents and objects in general')
]

{ #category : 'examples' }
GtPdfwBookExamples >> firstTwentyBookPages [
	"WRITER.md §W14.3 (W9): the first 20 pages of the book in table-of-contents order that are short and have text"
	<gtExample>
	| pages |
	pages := (((GtPdfwLepiterExport database: self bookDatabase) entries
				collect: [:each | each page]) select: [:each | self isShortTextPage: each])
				first: 20.
	self assert: (pages collect: [:each | each title]) asArray
		equals: self expectedFirstTwentyTitles.
	^pages
]

{ #category : 'examples' }
GtPdfwBookExamples >> firstTwentyBookPagesExport [
	"WRITER.md §W14.3 (W9): the twenty pages exported without figures within 30 s; the oracle passes. They name no existing code, so there is no code appendix (§W11.6): the table of contents and the twenty chapters. The numbers of links and figures depend on the version of the book, so the example checks that every figure is skipped and every link to a page that is not exported is counted as a problem"
	<gtExample>
	| result milliseconds linkCounts figureCounts |
	milliseconds := Time millisecondsToRun: 
					[result := (GtPdfwLepiterExport pages: self firstTwentyBookPages
								title: 'Glamorous Toolkit Book')
								figures: GtPdfwNoFigures new;
								exportToBytes].
	self assert: milliseconds < 30000.
	GtPdfwOracle assertedCheckOf: result execution.
	self assert: result pageCount equals: 21.
	self assert: (result chapters collect: [:each | each title]) asArray
		equals: self expectedFirstTwentyTitles.
	self assert: (result chapters collect: [:each | each firstPage]) asArray
		equals: (2 to: 21) asArray.
	self assert: result chapters last lastPage equals: 21.
	linkCounts := (result statistics linkCounts collect: [:each | each value])
				asArray.
	self assert: (linkCounts first: 3) equals: #(21 0 0).
	self assert: linkCounts last > 0.
	figureCounts := result statistics figureCounts.
	self assert: (figureCounts collect: [:each | each kind]) asSet
		equals: #('element' 'example') asSet.
	self assert: (figureCounts
				allSatisfy: [:each | each count > 0 and: [each skipped = each count]]).
	self
		assert: (result problems collect: [:each | each class name]) asSet asArray
		equals: #(#GtPdfwPageNotExported).
	self
		assert: (result problems inject: 0 into: [:sum :each | sum + each count])
		equals: linkCounts last.
	(FileLocator temp / 'gtpdfw' / 'w9-twenty-pages.pdf')
		ensureDelete;
		binaryWriteStreamDo: [:aStream | aStream nextPutAll: result bytes].
	^result
]

{ #category : 'examples' }
GtPdfwBookExamples >> gtBookExport [
	"WRITER.md §W15.9: the settings of the whole-book export, which this example does not run"
	<gtExample>
	| export |
	export := GtPdfwLepiterExport gtBook.
	self assert: export entries size equals: self bookDatabase pages size.
	self assert: export wantsCodeAppendix not.
	self assert: export isMeasuringMemory.
	self assert: export skippedExamples
		equals: #('PatternScripterExamples>>moldableDataWrapperWrappedGitHubOrganizationDataScript').
	self assert: export publicUrl baseUrl equals: 'https://book.gtoolkit.com/'.
	^export
]

{ #category : 'helpers' }
GtPdfwBookExamples >> isShortTextPage: aLePage [
	"WRITER.md §W14.3 (W9): at least one text snippet and no more than 40 snippets, counted at every depth"
	| snippets |
	snippets := aLePage allChildrenDepthFirst.
	^snippets size <= 40
		and: [snippets anySatisfy: [:each | each isTextSnippet]]
]
