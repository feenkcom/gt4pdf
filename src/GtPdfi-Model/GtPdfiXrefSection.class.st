"
I am the abstract root of the xref sections of a scanned file, holding the entries of one section and its byte range. My subclasses, an xref table and a cross-reference stream, provide the trailer, from which I read /Prev.
"
Class {
	#name : 'GtPdfiXrefSection',
	#superclass : 'Object',
	#instVars : [
		'scan',
		'range',
		'entries'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiXrefSection >> entries [
	^entries
]

{ #category : 'accessing' }
GtPdfiXrefSection >> findings [
	^scan findings
		select: [:each | each subject == self or: [entries includes: each subject]]
]

{ #category : 'views' }
GtPdfiXrefSection >> gtEntriesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Entries';
		question: 'Which entries does this xref section declare, and which of them drift from the objects in the file?';
		priority: 10;
		items: [entries];
		column: 'Number'
			text: [:each | each number printString]
			width: 60;
		column: 'Kind'
			text: [:each | each kindName]
			width: 80;
		column: 'Gen'
			text: [:each | each generation printString]
			width: 50;
		column: 'Declared'
			text: [:each | each declaredDescription]
			width: 200;
		column: 'Target'
			text: [:each | each target printString]
			width: 200;
		column: 'Drift'
			text: [:each | each driftDescription asRopedText foreground: Color red]
]

{ #category : 'views' }
GtPdfiXrefSection >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Which bytes make up this xref section?';
		priority: 20;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiXrefSection >> gtTrailerFor: aView [
	<gtView>
	^(aView forward)
		title: 'Trailer';
		question: 'What does the trailer of this xref section contain?';
		priority: 30;
		object: [self trailer dictionary];
		view: #gtValueTreeFor:
]

{ #category : 'testing' }
GtPdfiXrefSection >> hasPrev [
	^self prevValue isNull not
]

{ #category : 'testing' }
GtPdfiXrefSection >> isTable [
	^false
]

{ #category : 'accessing' }
GtPdfiXrefSection >> kindName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiXrefSection >> prevOffset [
	^self prevValue integerOr: -1
]

{ #category : 'accessing' }
GtPdfiXrefSection >> prevValue [
	^self trailer dictionary at: 'Prev'
]

{ #category : 'printing' }
GtPdfiXrefSection >> printOn: aStream [
	aStream
		nextPutAll: 'xref ';
		nextPutAll: self kindName;
		nextPutAll: ' @';
		print: range start;
		nextPutAll: ' (';
		print: entries size;
		nextPutAll: ' entries)'
]

{ #category : 'accessing' }
GtPdfiXrefSection >> range [
	^range
]

{ #category : 'accessing' }
GtPdfiXrefSection >> revision [
	^scan revisions detect: [:each | each xrefSections includes: self]
		ifNone: [GtPdfiNoRevision new]
]

{ #category : 'accessing' }
GtPdfiXrefSection >> scan [
	^scan
]

{ #category : 'accessing' }
GtPdfiXrefSection >> trailer [
	^self subclassResponsibility
]
