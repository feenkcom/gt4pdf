"
I am the abstract record of a content stream: its decoded content and one command record per command that wrote it.
"
Class {
	#name : 'GtPdfwContentRecord',
	#superclass : 'Object',
	#instVars : [
		'content',
		'commandRecords'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'recording' }
GtPdfwContentRecord >> add: aCommandRecord bytes: aByteArray [
	content nextPutAll: aByteArray.
	commandRecords add: aCommandRecord.
	aCommandRecord contentRecord: self
]

{ #category : 'accessing' }
GtPdfwContentRecord >> bytesIn: anInterval [
	^self content copyFrom: anInterval first to: anInterval last
]

{ #category : 'accessing' }
GtPdfwContentRecord >> commandRecords [
	^commandRecords asArray
]

{ #category : 'previewing' }
GtPdfwContentRecord >> commands [
	^commandRecords asArray collect: [:each | each command]
]

{ #category : 'accessing' }
GtPdfwContentRecord >> content [
	^content contents
]

{ #category : 'accessing' }
GtPdfwContentRecord >> formRecords [
	"WRITER.md §W6.7: a form command's record holds the form record the first time the form is written"
	| formRecords |
	formRecords := OrderedCollection new.
	commandRecords do: [:each | each formRecord addTo: formRecords].
	^formRecords asArray
]

{ #category : 'views' }
GtPdfwContentRecord >> gtBytesFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Bytes';
		question: 'Which decoded content did the commands of this page or form write?';
		priority: 20;
		text: [self content asString asRopedText glamorousCodeFont]
]

{ #category : 'views' }
GtPdfwContentRecord >> gtCommandsFor: aView [
	<gtView>
	^GtPdfwCommandRecord
		listOf: [self commandRecords]
		question: 'Which commands wrote this content, which bytes and operators did each write, and which objects?'
		on: aView
]

{ #category : 'views' }
GtPdfwContentRecord >> gtOperatorsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Operators';
		question: 'Which operators does this content hold, and which command wrote each?';
		priority: 30;
		items: 
				[commandRecords
					flatCollect: [:record | record operators collect: [:each | each -> record]]];
		column: 'Operator'
			text: [:each | each key]
			width: 80;
		column: 'Command'
			text: [:each | each value index printString , ' ' , each value command description];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfwContentRecord >> gtPreviewFor: aView [
	<gtView>
	^(aView forward)
		title: 'Preview';
		question: 'What does this content look like, drawn from its commands?';
		priority: 15;
		object: [self preview];
		view: #gtPreviewFor:
]

{ #category : 'printing' }
GtPdfwContentRecord >> highlightedTextOf: anInterval [
	| text |
	text := self content asString asRopedText glamorousCodeFont.
	anInterval isEmpty
		ifFalse: 
			[(text from: anInterval first to: anInterval last)
				highlight: (Color yellow alpha: 0.6)].
	^text
]

{ #category : 'printing' }
GtPdfwContentRecord >> highlightedTextOfLastCommand [
	^self highlightedTextOf: (commandRecords isEmpty
				ifTrue: [1 to: 0]
				ifFalse: [commandRecords last interval])
]

{ #category : 'initialization' }
GtPdfwContentRecord >> initialize [
	super initialize.
	content := WriteStream on: (ByteArray new: 1024).
	commandRecords := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwContentRecord >> lastCommandRecord [
	^commandRecords last
]

{ #category : 'accessing' }
GtPdfwContentRecord >> operators [
	^(commandRecords flatCollect: [:each | each operators]) asArray
]

{ #category : 'previewing' }
GtPdfwContentRecord >> preview [
	^(self previewTarget)
		run: self commands;
		preview
]

{ #category : 'previewing' }
GtPdfwContentRecord >> previewHighlighting: aCommand [
	^self previewTarget previewOf: self commands thenHighlighting: aCommand
]

{ #category : 'previewing' }
GtPdfwContentRecord >> previewTarget [
	self subclassResponsibility
]

{ #category : 'previewing' }
GtPdfwContentRecord >> previewUpTo: aCommandRecord [
	| position |
	position := commandRecords indexOf: aCommandRecord.
	^self previewTarget previewOf: (self commands first: position - 1)
		thenDrawingHighlighted: aCommandRecord command
]

{ #category : 'accessing' }
GtPdfwContentRecord >> recordAt: anOffset [
	"WRITER.md §W6.7: which command wrote the byte at this 1-based offset of the decoded content"
	^commandRecords detect: [:each | each interval includes: anOffset]
]
