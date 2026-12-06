"
I am the abstract command source of long drawing-level documents: I produce the commands of each page only when the previous page has been taken.
"
Class {
	#name : 'GtPdfwPageSource',
	#superclass : 'GtPdfwCommandSource',
	#instVars : [
		'pageIndex',
		'pending'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'testing' }
GtPdfwPageSource >> atEnd [
	"WRITER.md §W6.5: a page is asked for only when the previous one has been taken"
	[pending isEmpty and: [pageIndex < self size]] whileTrue: 
			[pageIndex := pageIndex + 1.
			pending addAll: (self commandsOfPage: pageIndex)].
	^pending isEmpty
]

{ #category : 'accessing' }
GtPdfwPageSource >> commands [
	^((1 to: self size) flatCollect: [:each | self commandsOfPage: each])
		asArray
]

{ #category : 'accessing' }
GtPdfwPageSource >> commandsOfPage: anInteger [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwPageSource >> description [
	^'page source of ' , self size printString , ' pages, '
		, pageIndex printString , ' asked for'
]

{ #category : 'views' }
GtPdfwPageSource >> gtCommandsFor: aView [
	<gtView>
	^GtPdfwScriptEntry
		listOf: self
		question: 'Which commands will write these pages, in order, and where does each come from?'
		on: aView
]

{ #category : 'views' }
GtPdfwPageSource >> gtPreviewFor: aView [
	"A page source can be long: the preview shows its first ten pages"
	<gtView>
	^GtPdfwPagePreview
		listOf: 
			[(1 to: (self size min: 10))
				flatCollect: [:each | GtPdfwPagePreview pagesOf: (self commandsOfPage: each)]]
		question: 'What do the first ten pages of this source look like, drawn from their commands?'
		on: aView
]

{ #category : 'initialization' }
GtPdfwPageSource >> initialize [
	super initialize.
	pageIndex := 0.
	pending := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwPageSource >> materializedScript [
	"WRITER.md §W10.3: the commands a player steps through, every page asked once"
	^GtPdfwScript commands: self commands
]

{ #category : 'accessing' }
GtPdfwPageSource >> next [
	self atEnd
		ifTrue: [GtPdfwWriterError signal: 'The page source is at its end'].
	^pending removeFirst
]

{ #category : 'accessing' }
GtPdfwPageSource >> pageIndex [
	^pageIndex
]

{ #category : 'previewing' }
GtPdfwPageSource >> previewUpTo: anIndex [
	^GtPdfwPagePreview of: self commands upTo: anIndex
]

{ #category : 'accessing' }
GtPdfwPageSource >> size [
	self subclassResponsibility
]
