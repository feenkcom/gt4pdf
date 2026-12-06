"
I open the bytes of a finished execution in GtPdfi and map each operation of its recorded pages, and of the forms drawn on them, to the command record that wrote it.
"
Class {
	#name : 'GtPdfwInspection',
	#superclass : 'Object',
	#instVars : [
		'execution',
		'document',
		'operationsByRecord',
		'recordsByOperation'
	],
	#category : 'GtPdfw-Tools',
	#package : 'GtPdfw-Tools'
}

{ #category : 'instance creation' }
GtPdfwInspection class >> execution: aFinishedExecution [
	^self execution: aFinishedExecution backend: GtPdfiNoBackend new
]

{ #category : 'instance creation' }
GtPdfwInspection class >> execution: aFinishedExecution backend: aBackend [
	^self new setExecution: aFinishedExecution backend: aBackend
]

{ #category : 'instance creation' }
GtPdfwInspection class >> executionWithMutool: aFinishedExecution [
	"WRITER.md §W10.4: a mutool backend when it is available"
	| backend |
	backend := GtPdfiMutoolBackend rasterScale: 1.
	^self execution: aFinishedExecution
		backend: (backend isAvailable
				ifTrue: [backend]
				ifFalse: [GtPdfiNoBackend new])
]

{ #category : 'mapping' }
GtPdfwInspection class >> record: aCommandRecord contains: anOperation [
	"GtPdfi ranges are 0-based with an exclusive stop (INSTRUCTIONS.md: Range); command record intervals are 1-based and inclusive"
	^aCommandRecord interval notEmpty and: 
			[anOperation range start + 1 >= aCommandRecord interval first
				and: [anOperation range stop <= aCommandRecord interval last]]
]

{ #category : 'rendering' }
GtPdfwInspection class >> renderedCurrentPageOf: anExecution [
	"WRITER.md §W10.3: the current page's PDF rendered by mutool at scale 1"
	| backend |
	backend := GtPdfiMutoolBackend rasterScale: 1.
	backend isAvailable
		ifFalse: 
			[^'Render with mutool: mutool is not available, so the page is not rendered.'].
	^anExecution currentPageExecution ifPageExecution: 
			[:aPageExecution |
			(GtPdfiDocument
				bytes: aPageExecution bytes
				name: 'GtPdfw current page'
				backend: backend) pages
				first]
		ifNone: [:aNoPageExecution | aNoPageExecution]
]

{ #category : 'accessing' }
GtPdfwInspection >> commandRecordOf: anOperation ifNone: aBlock [
	^recordsByOperation at: anOperation ifAbsent: aBlock
]

{ #category : 'accessing' }
GtPdfwInspection >> commandRecords [
	"The command records of the recorded pages, each followed by those of the form it wrote first"
	| result |
	result := OrderedCollection new.
	execution records do: 
			[:pageRecord |
			pageRecord commandRecords do: 
					[:each |
					| formRecords |
					result add: each.
					formRecords := OrderedCollection new.
					each formRecord addTo: formRecords.
					formRecords do: [:formRecord | result addAll: formRecord commandRecords]]].
	^result asArray
]

{ #category : 'accessing' }
GtPdfwInspection >> document [
	^document
]

{ #category : 'accessing' }
GtPdfwInspection >> execution [
	^execution
]

{ #category : 'views' }
GtPdfwInspection >> gtCommandsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Commands';
		question: 'Which operations of the written file did each recorded command write?';
		priority: 10;
		items: [self commandRecords];
		column: 'Index'
			text: [:each | each index]
			width: 50;
		column: 'Command' text: [:each | each command description];
		column: 'Operators written'
			text: [:each | ' ' join: each operators]
			width: 140;
		column: 'Operations found'
			text: 
				[:each |
				' ' join: ((self operationsOf: each)
							collect: [:operation | operation name asString])]
			width: 140;
		send: [:each | each]
]

{ #category : 'views' }
GtPdfwInspection >> gtPagesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Pages';
		question: 'Which pages does the written file have, as the inspector reads them?';
		priority: 20;
		object: [document];
		view: #gtPagesFor:
]

{ #category : 'private' }
GtPdfwInspection >> map: aCollectionOfOperations to: aCollectionOfCommandRecords [
	"Both are in content order and the intervals do not overlap, so one pass over each finds every operation's record"
	| records index |
	records := aCollectionOfCommandRecords asArray.
	index := 1.
	aCollectionOfOperations do: 
			[:operation |
			
			[index <= records size
				and: [self record: (records at: index) endsBefore: operation]]
					whileTrue: [index := index + 1].
			(index <= records size
				and: [GtPdfwInspection record: (records at: index) contains: operation])
					ifTrue: 
						[| record |
						record := records at: index.
						recordsByOperation at: operation put: record.
						(operationsByRecord at: record ifAbsentPut: [OrderedCollection new])
							add: operation]]
]

{ #category : 'private' }
GtPdfwInspection >> mapRecords [
	"WRITER.md §W10.4: each operation of a recorded page, and of the forms drawn on it, to the command record whose bytes contain it"
	| formRecords |
	formRecords := Dictionary new.
	execution records do: 
			[:each |
			each formRecords
				do: [:formRecord | formRecords at: formRecord formReference number put: formRecord]].
	self recordedPages do: 
			[:pageAndRecord |
			self map: pageAndRecord key operations
				to: pageAndRecord value commandRecords.
			pageAndRecord key contents formInvocations do: 
					[:invocation |
					formRecords at: invocation contents form object number
						ifPresent: 
							[:formRecord |
							self map: invocation contents operations to: formRecord commandRecords]]]
]

{ #category : 'accessing' }
GtPdfwInspection >> operations [
	"Every operation of the recorded pages and of the forms drawn on them"
	^(self recordedPages flatCollect: 
			[:pageAndRecord |
			pageAndRecord key operations , (pageAndRecord key contents formInvocations
						flatCollect: [:each | each contents operations])])
		asArray
]

{ #category : 'accessing' }
GtPdfwInspection >> operationsOf: aCommandRecord [
	^(operationsByRecord at: aCommandRecord ifAbsent: [#()]) asArray
]

{ #category : 'printing' }
GtPdfwInspection >> printOn: aStream [
	aStream
		nextPutAll: 'inspection, ';
		print: recordsByOperation size;
		nextPutAll: ' operations mapped to ';
		print: operationsByRecord size;
		nextPutAll: ' command records'
]

{ #category : 'private' }
GtPdfwInspection >> record: aCommandRecord endsBefore: anOperation [
	"An empty interval holds nothing; see record:contains: for the two kinds of ranges"
	^aCommandRecord interval isEmpty
		or: [aCommandRecord interval last < (anOperation range start + 1)]
]

{ #category : 'private' }
GtPdfwInspection >> recordedPages [
	^(execution records
		select: [:each | each pageIndex between: 1 and: document pages size])
			collect: [:each | (document pages at: each pageIndex) -> each]
]

{ #category : 'initialization' }
GtPdfwInspection >> setExecution: aFinishedExecution backend: aBackend [
	execution := aFinishedExecution.
	document := GtPdfiDocument
				bytes: aFinishedExecution bytes
				name: 'GtPdfw'
				backend: aBackend.
	operationsByRecord := IdentityDictionary new.
	recordsByOperation := IdentityDictionary new.
	self mapRecords
]

{ #category : 'accessing' }
GtPdfwInspection >> unmappedOperations [
	^self operations reject: [:each | recordsByOperation includesKey: each]
]
