"
Examples on the Glamorous Toolkit Book: the export of its first twenty short pages without figures, and the settings of the whole-book export, which no example runs.
"
Class {
	#name : 'GtPdfwBookExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'accessing' }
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
	"WRITER.md §W14.3 (W9): the twenty pages exported without figures within 30 s; the oracle passes"
	<gtExample>
	| result milliseconds |
	milliseconds := Time millisecondsToRun: 
					[result := (GtPdfwLepiterExport pages: self firstTwentyBookPages
								title: 'Glamorous Toolkit Book')
								figures: GtPdfwNoFigures new;
								exportToBytes].
	self assert: milliseconds < 30000.
	self assert: (GtPdfwOracle check: result execution) isSuccess.
	self assert: result pageCount equals: 22.
	self assert: (result chapters collect: [:each | each title]) asArray
		equals: self expectedFirstTwentyTitles.
	self assert: (result chapters collect: [:each | each firstPage]) asArray
		equals: (2 to: 21) asArray.
	self assert: result chapters last lastPage equals: 21.
	self assert: (result statistics linkCounts collect: [:each | each value])
				asArray
		equals: #(21 0 0 60).
	self
		assert: ((result statistics figureCounts collect: 
					[:each |
					
					{each kind.
					each count.
					each skipped}])
				asSortedCollection: [:a :b | a first <= b first]) asArray
		equals: #(#('element' 4 4) #('example' 7 7)).
	self
		assert: (result problems collect: [:each | each class name]) asSet asArray
		equals: #(#GtPdfwPageNotExported).
	self assert: result problems size equals: 42.
	self
		assert: (result problems inject: 0 into: [:sum :each | sum + each count])
		equals: 60.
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
	self assert: export hasCodeAppendix not.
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
