"
I execute the commands of a source on a target one at a time, and record per page which bytes, operators and objects each command wrote.
"
Class {
	#name : 'GtPdfwExecution',
	#superclass : 'Object',
	#instVars : [
		'source',
		'target',
		'recording',
		'nextIndex',
		'nextCommand',
		'currentCommand',
		'isFinished',
		'pageRecords',
		'documentRecords',
		'currentPageRecord',
		'deferredRequests',
		'deferredCommands',
		'haltPolicy'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwExecution class >> inMemorySource: aCommandSource mode: aWriteMode recording: aRecordingPolicy [
	"WRITER.md §W4.6: pdfBytes and execution write into memory"
	^self
		source: aCommandSource
		sink: (GtPdfwMemorySink mode: aWriteMode)
		recording: aRecordingPolicy
]

{ #category : 'running' }
GtPdfwExecution class >> recordedRunOf: aCommandSource [
	"WRITER.md §W6.6: a finished execution in readable mode that records everything"
	^(self
		inMemorySource: aCommandSource
		mode: GtPdfwReadableMode new
		recording: GtPdfwRecordAll new)
		run;
		yourself
]

{ #category : 'running' }
GtPdfwExecution class >> runOf: aCommandSource toFile: aFileReference [
	"WRITER.md §W4.4: files are written in compact mode"
	^self
		runOf: aCommandSource
		toFile: aFileReference
		mode: GtPdfwCompactMode new
]

{ #category : 'instance creation' }
GtPdfwExecution class >> runOf: aCommandSource toFile: aFileReference mode: aWriteMode [
	| sink |
	sink := GtPdfwFileSink on: aFileReference mode: aWriteMode.
	^sink abandonIfCurtailed: 
			[| execution |
			execution := self
						source: aCommandSource
						sink: sink
						recording: GtPdfwNoRecording new.
			execution run.
			execution]
]

{ #category : 'instance creation' }
GtPdfwExecution class >> source: aCommandSource sink: aByteSink recording: aRecordingPolicy [
	"WRITER.md §W3.1: a PDF target over a document writer over a file writer, in the mode of the sink"
	^self
		source: aCommandSource
		target: (GtPdfwPdfTarget
				on: (GtPdfwDocumentWriter on: (GtPdfwFileWriter on: aByteSink)))
		recording: aRecordingPolicy
]

{ #category : 'instance creation' }
GtPdfwExecution class >> source: aCommandSource target: aTarget recording: aRecordingPolicy [
	^self new
		setSource: aCommandSource
		target: aTarget
		recording: aRecordingPolicy
]

{ #category : 'running' }
GtPdfwExecution class >> unrecordedRunOf: aCommandSource mode: aWriteMode [
	^(self
		inMemorySource: aCommandSource
		mode: aWriteMode
		recording: GtPdfwNoRecording new)
		run;
		yourself
]

{ #category : 'private' }
GtPdfwExecution >> addDocumentRecord: aCommandRecord [
	recording recordsDocumentCommands
		ifTrue: [documentRecords add: aCommandRecord]
]

{ #category : 'accessing' }
GtPdfwExecution >> bytes [
	^target bytes
]

{ #category : 'accessing' }
GtPdfwExecution >> currentCommand [
	^currentCommand
]

{ #category : 'current page' }
GtPdfwExecution >> currentPageExecution [
	"WRITER.md §W10.2: a new, finished execution of the current page so far; the running execution is not changed"
	^currentPageRecord pageExecutionClosingGroups: target groupDepth
]

{ #category : 'accessing' }
GtPdfwExecution >> currentPageIndex [
	^target currentPageIndex
]

{ #category : 'current page' }
GtPdfwExecution >> currentPagePdfBytes [
	^self currentPageExecution bytes
]

{ #category : 'accessing' }
GtPdfwExecution >> currentPageRecord [
	^currentPageRecord
]

{ #category : 'running' }
GtPdfwExecution >> debug [
	"WRITER.md §W10.5: the halt before the first command opens the GT debugger on this new process"
	haltPolicy := GtPdfwHaltBeforeFirstCommand new.
	^[self run] forkAt: Processor activePriority - 1 named: 'GtPdfw execution'
]

{ #category : 'accessing' }
GtPdfwExecution >> documentRecords [
	^documentRecords asArray
]

{ #category : 'private' }
GtPdfwExecution >> executeCommand: aCommand [
	| start objectCount wasInsidePage record |
	start := target contentSize.
	objectCount := target writtenObjectCount.
	wasInsidePage := target isInsidePage.
	target beginCommandIndex: nextIndex.
	aCommand executeOn: target.
	record := GtPdfwCommandRecord
				index: nextIndex
				command: aCommand
				interval: (start + 1 to: start + target commandBytes size)
				operators: target commandOperators
				objects: (target writtenObjectsAfter: objectCount)
				formRecord: target commandFormRecord.
	(wasInsidePage not and: [target isInsidePage])
		ifTrue: [self startPageRecord].
	(wasInsidePage or: [target isInsidePage])
		ifTrue: [currentPageRecord add: record bytes: target commandBytes]
		ifFalse: [self addDocumentRecord: record].
	currentCommand := aCommand.
	nextIndex := nextIndex + 1.
	nextCommand := self takeNextCommand.
	nextCommand becomeNextIn: self
]

{ #category : 'private' }
GtPdfwExecution >> executeNotingDeferredPages: aCommand [
	"The pages are noted before the command runs, because the next command is taken at the end of its step; they take the places after the pages written so far"
	1 to: aCommand count
		do: 
			[:each |
			deferredRequests add: (GtPdfwDeferredPageRequest
						command: aCommand
						number: each
						pageIndex: self pageCount + each)].
	self executeCommand: aCommand
]

{ #category : 'private' }
GtPdfwExecution >> finishTarget [
	"WRITER.md §W6.6: the step that executes the last command also finishes the target"
	target endOfSource.
	target finish.
	isFinished := true
]

{ #category : 'views' }
GtPdfwExecution >> gtCommandsFor: aView [
	<gtView>
	^GtPdfwCommandRecord
		listOf: 
			[currentPageRecord commandRecords
				, {GtPdfwPendingCommandRecord label: 'next' command: nextCommand}
					, (source pendingCommands
							collect: [:each | GtPdfwPendingCommandRecord label: 'pending' command: each])]
		question: 'Which commands of the current page ran, which bytes and operators did each write, and which come next?'
		on: aView
]

{ #category : 'views' }
GtPdfwExecution >> gtContentBytesFor: aView [
	<gtView>
	<gtContextView>
	^(aView textEditor)
		title: 'Content bytes';
		question: 'Which decoded content has the current page so far, and which bytes did the last command write?';
		priority: 20;
		text: [target contentTextOfLastCommandIn: currentPageRecord]
]

{ #category : 'views' }
GtPdfwExecution >> gtGraphicsStateFor: aView [
	<gtView>
	<gtContextView>
	^(aView forward)
		title: 'Graphics state';
		question: 'Which graphics state is in effect, as the writer tracks it?';
		priority: 30;
		object: [target];
		view: #gtGraphicsStateFor:
]

{ #category : 'views' }
GtPdfwExecution >> gtNextCommandFor: aView [
	<gtView>
	<gtContextView>
	^(aView forward)
		title: 'Next command';
		question: 'Which command will the next step execute?';
		priority: 25;
		object: [nextCommand];
		view: #gtDescriptionFor:
]

{ #category : 'views' }
GtPdfwExecution >> gtObjectsWrittenFor: aView [
	<gtView>
	^(aView forward)
		title: 'Objects written';
		question: 'Which PDF objects have been written so far?';
		priority: 40;
		object: [target];
		view: #gtObjectsWrittenFor:
]

{ #category : 'views' }
GtPdfwExecution >> gtPagePreviewFor: aView [
	<gtView>
	<gtContextView>
	^(aView forward)
		title: 'Page preview';
		question: 'What does the current page look like so far, with the next command outlined?';
		priority: 15;
		object: [currentPageRecord previewHighlighting: nextCommand];
		view: #gtPreviewFor:
]

{ #category : 'views' }
GtPdfwExecution >> gtProblemsFor: aView [
	<gtView>
	^(GtPdfwProblem
		listOf: [self problems]
		question: 'What could this execution not write exactly as asked, and where did it come from?'
		on: aView) priority: 50
]

{ #category : 'private' }
GtPdfwExecution >> haltBeforeNextCommand [
	"WRITER.md §W10.5: the execution signals the halt, so that the context the debugger selects first has the execution as its receiver"
	GtPdfwCommandHalt signalFor: self
]

{ #category : 'accessing' }
GtPdfwExecution >> haltPolicy: aHaltPolicy [
	haltPolicy := aHaltPolicy
]

{ #category : 'current page' }
GtPdfwExecution >> ifPageExecution: aBlock ifNone: aNoneBlock [
	^aBlock value: self
]

{ #category : 'testing' }
GtPdfwExecution >> isFinished [
	^isFinished
]

{ #category : 'accessing' }
GtPdfwExecution >> nextCommand [
	^nextCommand
]

{ #category : 'accessing' }
GtPdfwExecution >> nextIndex [
	^nextIndex
]

{ #category : 'accessing' }
GtPdfwExecution >> pageCount [
	^target pageCount
]

{ #category : 'printing' }
GtPdfwExecution >> printOn: aStream [
	aStream
		nextPutAll: 'execution, ';
		print: nextIndex - 1;
		nextPutAll: ' commands executed, ';
		print: target pageCount;
		nextPutAll: ' pages';
		nextPutAll: (isFinished ifTrue: [', finished'] ifFalse: [''])
]

{ #category : 'accessing' }
GtPdfwExecution >> problems [
	"The target's problems, then those found while the source made its commands"
	^target problems asArray , source problems asArray
]

{ #category : 'accessing' }
GtPdfwExecution >> records [
	^pageRecords asArray
]

{ #category : 'running' }
GtPdfwExecution >> run [
	[isFinished] whileFalse: [self step]
]

{ #category : 'running' }
GtPdfwExecution >> runHalting [
	"WRITER.md §W10.5: in the current process, halting before the first command"
	haltPolicy := GtPdfwHaltBeforeFirstCommand new.
	self run
]

{ #category : 'running' }
GtPdfwExecution >> runTo: anInteger [
	[isFinished not and: [nextIndex <= anInteger]] whileTrue: [self step]
]

{ #category : 'running' }
GtPdfwExecution >> runToEndOfPage [
	[isFinished] whileFalse: 
			[self step.
			currentCommand isEndPage ifTrue: [^self]]
]

{ #category : 'initialization' }
GtPdfwExecution >> setSource: aCommandSource target: aTarget recording: aRecordingPolicy [
	source := aCommandSource.
	target := aTarget.
	recording := aRecordingPolicy.
	nextIndex := 1.
	currentCommand := GtPdfwNoCommand new.
	isFinished := false.
	pageRecords := OrderedCollection new.
	documentRecords := OrderedCollection new.
	currentPageRecord := GtPdfwNoPageRecord new.
	deferredRequests := OrderedCollection new.
	deferredCommands := OrderedCollection new.
	haltPolicy := GtPdfwNoHalt new.
	nextCommand := self takeNextCommand
]

{ #category : 'accessing' }
GtPdfwExecution >> source [
	^source
]

{ #category : 'private' }
GtPdfwExecution >> startPageRecord [
	(recording recordsPageIndex: target currentPageIndex)
		ifTrue: 
			[currentPageRecord := GtPdfwPageRecord
						pageIndex: target currentPageIndex
						pageReference: target currentPageReference
						pageSize: target currentPageSize.
			pageRecords add: currentPageRecord]
		ifFalse: [currentPageRecord := GtPdfwNoPageRecord new]
]

{ #category : 'running' }
GtPdfwExecution >> step [
	isFinished ifTrue: [^self].
	(haltPolicy haltsBefore: self) ifTrue: [self haltBeforeNextCommand].
	nextCommand stepIn: self
]

{ #category : 'private' }
GtPdfwExecution >> takeDeferredCommand [
	"WRITER.md §W5.10, §W6.6: after the source, the deferred pages one after the other, each asked for its content when its turn comes"
	(deferredCommands isEmpty and: [deferredRequests notEmpty])
		ifTrue: 
			[target endOfSource.
			deferredCommands
				addAll: (deferredRequests removeFirst commandsIn: target deferredContext)].
	^deferredCommands isEmpty
		ifTrue: [GtPdfwNoCommand new]
		ifFalse: [deferredCommands removeFirst]
]

{ #category : 'private' }
GtPdfwExecution >> takeNextCommand [
	source atEnd ifFalse: [^source next].
	^self takeDeferredCommand
]

{ #category : 'accessing' }
GtPdfwExecution >> target [
	^target
]
