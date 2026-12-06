"
I am the command source of a flow document: the label, deferred-pages and information commands, then the pages of each chapter, which I lay out only when the previous chapter's last command has been taken. I keep the problems the layout found.
"
Class {
	#name : 'GtPdfwLayoutCommandSource',
	#superclass : 'GtPdfwCommandSource',
	#instVars : [
		'document',
		'chapterSource',
		'tableOfContentsPages',
		'pending',
		'chapterIndex',
		'pageCount',
		'laidOutPages',
		'problems'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLayoutCommandSource class >> document: aFlowDocument [
	^self new setDocument: aFlowDocument
]

{ #category : 'accessing' }
GtPdfwLayoutCommandSource >> atEnd [
	"WRITER.md §W8.6: a chapter is built and laid out only when the last command of the previous one has been taken"
	[pending isEmpty] whileTrue: 
			[laidOutPages isEmpty
				ifTrue: 
					[chapterIndex >= chapterSource size ifTrue: [^true].
					self layOutNextChapter]
				ifFalse: [pending addAll: laidOutPages removeFirst commands]].
	^false
]

{ #category : 'accessing' }
GtPdfwLayoutCommandSource >> chapterSource [
	"The run of the document's chapter source that this command source builds its chapters in"
	^chapterSource
]

{ #category : 'accessing' }
GtPdfwLayoutCommandSource >> description [
	^'layout of ' , chapterSource size printString , ' chapters, '
		, chapterIndex printString , ' laid out'
]

{ #category : 'accessing' }
GtPdfwLayoutCommandSource >> layOutNextChapter [
	"The source keeps the laid-out pages until their commands are taken, never the chapter"
	chapterIndex := chapterIndex + 1.
	laidOutPages addAll: ((document layoutWithProblems: problems)
				pagesOfChapter: (chapterSource chapterAt: chapterIndex)
				firstPageIndex: tableOfContentsPages + pageCount + 1
				firstPageNumber: pageCount + 1).
	pageCount := pageCount + laidOutPages size
]

{ #category : 'accessing' }
GtPdfwLayoutCommandSource >> next [
	self atEnd
		ifTrue: [GtPdfwWriterError signal: 'The layout command source is at its end'].
	^pending removeFirst
]

{ #category : 'accessing' }
GtPdfwLayoutCommandSource >> pendingCommands [
	^pending asArray
]

{ #category : 'accessing' }
GtPdfwLayoutCommandSource >> problems [
	^problems asArray , chapterSource problems
]

{ #category : 'initialization' }
GtPdfwLayoutCommandSource >> setDocument: aFlowDocument [
	document := aFlowDocument.
	chapterSource := aFlowDocument chapterSource newRun.
	tableOfContentsPages := aFlowDocument tableOfContentsPageCount.
	pending := OrderedCollection withAll: aFlowDocument startCommands.
	chapterIndex := 0.
	pageCount := 0.
	laidOutPages := OrderedCollection new.
	problems := GtPdfwProblemList new
]
