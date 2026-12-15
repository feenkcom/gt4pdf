"
I am what one command wrote: the interval of its bytes in the decoded content, its operators and the objects written while it ran.
"
Class {
	#name : 'GtPdfwCommandRecord',
	#superclass : 'Object',
	#instVars : [
		'index',
		'command',
		'interval',
		'operators',
		'objects',
		'formRecord',
		'contentRecord'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwCommandRecord class >> index: anInteger command: aCommand interval: anInterval operators: anArray objects: aCollection [
	^self new
		setIndex: anInteger
		command: aCommand
		interval: anInterval
		operators: anArray
		objects: aCollection
]

{ #category : 'instance creation' }
GtPdfwCommandRecord class >> index: anInteger command: aCommand interval: anInterval operators: anArray objects: aCollection formRecord: aFormRecord [
	^(self
		index: anInteger
		command: aCommand
		interval: anInterval
		operators: anArray
		objects: aCollection) setFormRecord: aFormRecord
]

{ #category : 'views' }
GtPdfwCommandRecord class >> listOf: aBlock question: aString on: aView [
	^(aView columnedList)
		title: 'Commands';
		question: aString;
		priority: 10;
		items: aBlock;
		column: 'Index'
			text: [:each | each index]
			width: 50;
		column: 'Command' text: [:each | each command description];
		column: 'Bytes'
			text: [:each | each intervalText]
			width: 90;
		column: 'Operators'
			text: [:each | ' ' join: each operators]
			width: 140;
		column: 'Objects'
			text: [:each | each objectsText]
			width: 160;
		send: [:each | each spawned]
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> bytes [
	^contentRecord bytesIn: interval
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> command [
	^command
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> contentRecord [
	"The record of the page or form content this command wrote into"
	^contentRecord
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> contentRecord: aContentRecord [
	contentRecord := aContentRecord
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> formRecord [
	^formRecord
]

{ #category : 'views' }
GtPdfwCommandRecord >> gtBytesFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Bytes';
		question: 'Which bytes of the page or form content did this command write?';
		priority: 20;
		text: [contentRecord highlightedTextOf: interval]
]

{ #category : 'views' }
GtPdfwCommandRecord >> gtCommandsFor: aView [
	<gtView>
	^(GtPdfwCommandRecord
		listOf: [{self}]
		question: 'Which command does this record hold, which bytes and operators did it write, and which objects?'
		on: aView)
		send: [:each | each command];
		yourself
]

{ #category : 'views' }
GtPdfwCommandRecord >> gtOperatorsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Operators';
		question: 'Which operators did this command write, in order?';
		priority: 30;
		items: [operators];
		column: 'Operator' text: [:each | each]
]

{ #category : 'views' }
GtPdfwCommandRecord >> gtOriginFor: aView [
	<gtView>
	^(aView forward)
		title: 'Origin';
		question: 'From which block, snippet and page does the command of this record come?';
		priority: 35;
		object: [command origin];
		view: #gtChainFor:
]

{ #category : 'views' }
GtPdfwCommandRecord >> gtPreviewFor: aView [
	<gtView>
	^(aView forward)
		title: 'Preview';
		question: 'What does the page look like up to this command, with the command outlined?';
		priority: 15;
		object: [self preview];
		view: #gtPreviewFor:
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> index [
	^index
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> interval [
	^interval
]

{ #category : 'printing' }
GtPdfwCommandRecord >> intervalText [
	^interval first printString , ' to: ' , interval last printString
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> objectNumbersAndKinds [
	^objects collect: 
			[:each |
			
			{each number.
			each kind}]
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> objects [
	^objects
]

{ #category : 'printing' }
GtPdfwCommandRecord >> objectsText [
	^', '
		join: (objects collect: [:each | each number printString , ' ' , each kind])
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> operators [
	^operators
]

{ #category : 'previewing' }
GtPdfwCommandRecord >> preview [
	^contentRecord previewUpTo: self
]

{ #category : 'printing' }
GtPdfwCommandRecord >> printOn: aStream [
	aStream
		print: index;
		space;
		nextPutAll: command description;
		nextPutAll: ' (';
		nextPutAll: self intervalText;
		nextPut: $)
]

{ #category : 'initialization' }
GtPdfwCommandRecord >> setFormRecord: aFormRecord [
	formRecord := aFormRecord
]

{ #category : 'initialization' }
GtPdfwCommandRecord >> setIndex: anInteger command: aCommand interval: anInterval operators: anArray objects: aCollection [
	index := anInteger.
	command := aCommand.
	interval := anInterval.
	operators := anArray.
	objects := aCollection asArray.
	contentRecord := GtPdfwNoPageRecord new.
	formRecord := GtPdfwNoFormRecord new
]

{ #category : 'accessing' }
GtPdfwCommandRecord >> spawned [
	^self
]
