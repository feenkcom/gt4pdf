"
I collect drawing-level commands in order and write them as a PDF. GtPdfwPageBuilder adds the commands of a page.
"
Class {
	#name : 'GtPdfwScript',
	#superclass : 'Object',
	#instVars : [
		'commands',
		'problems'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwScript class >> commands: aCollection [
	^self commands: aCollection problems: #()
]

{ #category : 'instance creation' }
GtPdfwScript class >> commands: aCollection problems: aCollectionOfProblems [
	"WRITER.md §W12: the problems found while the commands were made, so that every execution of the script reports them"
	^self new setCommands: aCollection problems: aCollectionOfProblems
]

{ #category : 'building' }
GtPdfwScript >> add: aCommand [
	^commands add: aCommand
]

{ #category : 'accessing' }
GtPdfwScript >> commandSource [
	^GtPdfwListCommandSource commands: self commands problems: problems
]

{ #category : 'accessing' }
GtPdfwScript >> commands [
	^commands asArray
]

{ #category : 'writing' }
GtPdfwScript >> execution [
	^GtPdfwExecution recordedRunOf: self commandSource
]

{ #category : 'views' }
GtPdfwScript >> gtCommandsFor: aView [
	<gtView>
	^GtPdfwScriptEntry
		listOf: self
		question: 'Which commands will write this PDF, in order, and where does each come from?'
		on: aView
]

{ #category : 'views' }
GtPdfwScript >> gtPreviewFor: aView [
	<gtView>
	^GtPdfwPagePreview
		listOf: [GtPdfwPagePreview pagesOf: self commands]
		question: 'What do the pages of this script look like, drawn from their commands?'
		on: aView
]

{ #category : 'building' }
GtPdfwScript >> information: aDocumentInformation [
	self add: (GtPdfwInformationCommand information: aDocumentInformation)
]

{ #category : 'initialization' }
GtPdfwScript >> initialize [
	super initialize.
	commands := OrderedCollection new.
	problems := #()
]

{ #category : 'accessing' }
GtPdfwScript >> materializedScript [
	"WRITER.md §W10.3: the commands a player steps through, with the problems found while they were made"
	^self
]

{ #category : 'building' }
GtPdfwScript >> outline: aString level: anInteger destination: aName [
	self
		add: (GtPdfwOutlineCommand title: aString level: anInteger destination: aName)
]

{ #category : 'building' }
GtPdfwScript >> page: aPageSize do: aBlock [
	self add: (GtPdfwBeginPageCommand pageSize: aPageSize).
	aBlock value: (GtPdfwPageBuilder script: self).
	self add: GtPdfwEndPageCommand new
]

{ #category : 'building' }
GtPdfwScript >> pageLabel: aPageLabel [
	self add: (GtPdfwPageLabelCommand label: aPageLabel)
]

{ #category : 'writing' }
GtPdfwScript >> pdfBytes [
	^self pdfBytesIn: GtPdfwReadableMode new
]

{ #category : 'writing' }
GtPdfwScript >> pdfBytesIn: aWriteMode [
	^(GtPdfwExecution unrecordedRunOf: self commandSource mode: aWriteMode)
		bytes
]

{ #category : 'previewing' }
GtPdfwScript >> previewUpTo: anIndex [
	^GtPdfwPagePreview of: self commands upTo: anIndex
]

{ #category : 'printing' }
GtPdfwScript >> printOn: aStream [
	aStream
		nextPutAll: 'script, ';
		print: commands size;
		nextPutAll: ' commands'
]

{ #category : 'accessing' }
GtPdfwScript >> problems [
	^problems
]

{ #category : 'initialization' }
GtPdfwScript >> setCommands: aCollection problems: aCollectionOfProblems [
	commands := OrderedCollection withAll: aCollection.
	problems := aCollectionOfProblems asArray
]

{ #category : 'building' }
GtPdfwScript >> title: aString [
	self information: (GtPdfwDocumentInformation title: aString)
]

{ #category : 'writing' }
GtPdfwScript >> writeTo: aFileReference [
	^GtPdfwExecution runOf: self commandSource toFile: aFileReference
]

{ #category : 'writing' }
GtPdfwScript >> writeTo: aFileReference mode: aWriteMode [
	^GtPdfwExecution
		runOf: self commandSource
		toFile: aFileReference
		mode: aWriteMode
]
