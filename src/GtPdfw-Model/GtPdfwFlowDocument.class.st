"
I am a document described by chapters of blocks. My commands are a GtPdfwLayoutCommandSource that lays my chapters out one at a time; with more than one chapter I start with a table of contents, unless tableOfContents: false.
"
Class {
	#name : 'GtPdfwFlowDocument',
	#superclass : 'Object',
	#instVars : [
		'style',
		'template',
		'information',
		'chapterSource',
		'wantsTableOfContents'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFlowDocument class >> style: aStyle template: aPageTemplate chapterSource: aChapterSource [
	^(self new)
		style: aStyle;
		template: aPageTemplate;
		chapterSource: aChapterSource;
		yourself
]

{ #category : 'commands' }
GtPdfwFlowDocument >> asScript [
	"WRITER.md §W9: all the commands in one script, for small documents; the problems are known once the source is drained"
	| source commands |
	source := self commands.
	commands := OrderedCollection new.
	[source atEnd] whileFalse: [commands add: source next].
	^GtPdfwScript commands: commands problems: source problems
]

{ #category : 'building' }
GtPdfwFlowDocument >> chapter: aString do: aBlock [
	"WRITER.md §W8.2: the block is evaluated at once, for documents that fit in memory"
	chapterSource addChapterTitled: aString style: style do: aBlock
]

{ #category : 'commands' }
GtPdfwFlowDocument >> chapterAt: anIndex [
	"WRITER.md §W8.6: a flow document with that chapter alone, same style and template, no table of contents"
	^(GtPdfwFlowDocument
		style: style
		template: template
		chapterSource: (GtPdfwSingleChapterSource source: chapterSource index: anIndex))
		tableOfContents: false;
		yourself
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> chapterSource [
	^chapterSource
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> chapterSource: aChapterSource [
	"WRITER.md §W8.6: chapters built on demand"
	chapterSource := aChapterSource
]

{ #category : 'commands' }
GtPdfwFlowDocument >> commands [
	"WRITER.md §W8.6: a new command source that lays the chapters out one after the other, when they are needed"
	^GtPdfwLayoutCommandSource document: self
]

{ #category : 'writing' }
GtPdfwFlowDocument >> execution [
	^GtPdfwExecution recordedRunOf: self commands
]

{ #category : 'views' }
GtPdfwFlowDocument >> gtChaptersFor: aView [
	<gtView>
	^(aView forward)
		title: 'Chapters';
		question: 'Which chapters, at which levels, with which destinations, make the document?';
		priority: 10;
		object: [chapterSource];
		view: #gtChaptersFor:
]

{ #category : 'views' }
GtPdfwFlowDocument >> gtStyleFor: aView [
	<gtView>
	^(aView forward)
		title: 'Style';
		question: 'Which faces, sizes, line heights, spaces and colours does the style of this document use?';
		priority: 20;
		object: [style];
		view: #gtValuesFor:
]

{ #category : 'views' }
GtPdfwFlowDocument >> gtTemplateFor: aView [
	<gtView>
	^(aView forward)
		title: 'Template';
		question: 'On which page size, with which margins, header and footer, is this document laid out?';
		priority: 30;
		object: [template];
		view: #gtValuesFor:
]

{ #category : 'contents' }
GtPdfwFlowDocument >> hasTableOfContents [
	"WRITER.md §W8.7: with more than one chapter, unless turned off"
	^wantsTableOfContents and: [chapterSource size > 1]
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> information [
	^information
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> information: aDocumentInformation [
	information := aDocumentInformation
]

{ #category : 'initialization' }
GtPdfwFlowDocument >> initialize [
	super initialize.
	style := GtPdfwStyle default.
	template := GtPdfwPageTemplate a4.
	information := GtPdfwNoDocumentInformation new.
	wantsTableOfContents := true.
	chapterSource := GtPdfwListChapterSource new
]

{ #category : 'commands' }
GtPdfwFlowDocument >> layoutWithProblems: aProblemList [
	^GtPdfwLayout style: style template: template problems: aProblemList
]

{ #category : 'commands' }
GtPdfwFlowDocument >> materializedScript [
	"WRITER.md §W10.3: the commands a player steps through, with the problems of the layout and of the chapter source"
	^self asScript
]

{ #category : 'writing' }
GtPdfwFlowDocument >> pdfBytes [
	^self pdfBytesIn: GtPdfwReadableMode new
]

{ #category : 'writing' }
GtPdfwFlowDocument >> pdfBytesIn: aWriteMode [
	^(GtPdfwExecution unrecordedRunOf: self commands mode: aWriteMode) bytes
]

{ #category : 'printing' }
GtPdfwFlowDocument >> printOn: aStream [
	aStream
		nextPutAll: 'flow document of ';
		print: chapterSource size;
		nextPutAll: ' chapters'
]

{ #category : 'commands' }
GtPdfwFlowDocument >> startCommands [
	"WRITER.md §W8.7: lower roman labels, the deferred table of contents, decimal labels, the information"
	| commands |
	commands := OrderedCollection new.
	self hasTableOfContents
		ifTrue: 
			[| content |
			content := self tableOfContentsContent.
			commands
				add: (GtPdfwPageLabelCommand label: GtPdfwLowerRomanLabel new);
				add: (GtPdfwDeferredPagesCommand
							count: content pageCount
							size: template pageSize
							content: content);
				add: (GtPdfwPageLabelCommand label: GtPdfwDecimalLabel new)].
	commands addAll: information flowCommands.
	^commands
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> style [
	^style
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> style: aStyle [
	"Set it before chapter:do:, which builds its blocks with the style"
	style := aStyle
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> tableOfContents: aBoolean [
	wantsTableOfContents := aBoolean
]

{ #category : 'contents' }
GtPdfwFlowDocument >> tableOfContentsContent [
	^GtPdfwTableOfContents
		chapterSource: chapterSource
		style: style
		template: template
]

{ #category : 'contents' }
GtPdfwFlowDocument >> tableOfContentsPageCount [
	^self hasTableOfContents
		ifTrue: [self tableOfContentsContent pageCount]
		ifFalse: [0]
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> template [
	^template
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> template: aPageTemplate [
	template := aPageTemplate
]

{ #category : 'accessing' }
GtPdfwFlowDocument >> title: aString [
	self information: (GtPdfwDocumentInformation title: aString)
]

{ #category : 'writing' }
GtPdfwFlowDocument >> writeTo: aFileReference [
	^GtPdfwExecution runOf: self commands toFile: aFileReference
]

{ #category : 'writing' }
GtPdfwFlowDocument >> writeTo: aFileReference mode: aWriteMode [
	^GtPdfwExecution
		runOf: self commands
		toFile: aFileReference
		mode: aWriteMode
]
