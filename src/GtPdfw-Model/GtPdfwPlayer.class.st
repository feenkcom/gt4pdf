"
I step through the materialized commands of a script, a page source or a flow document chapter, keeping a current execution that I rebuild to step back. I announce GtPdfwPlayerStepped after every change.
"
Class {
	#name : 'GtPdfwPlayer',
	#superclass : 'Object',
	#instVars : [
		'commands',
		'problems',
		'execution',
		'announcer'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPlayer class >> on: aScriptOrPageSource [
	"WRITER.md §W10.3: the commands are materialized once"
	^self new setScript: aScriptOrPageSource materializedScript
]

{ #category : 'private' }
GtPdfwPlayer >> announceStepped [
	announcer announce: (GtPdfwPlayerStepped player: self)
]

{ #category : 'accessing' }
GtPdfwPlayer >> announcer [
	^announcer
]

{ #category : 'accessing' }
GtPdfwPlayer >> commands [
	^commands
]

{ #category : 'accessing' }
GtPdfwPlayer >> execution [
	^execution
]

{ #category : 'actions' }
GtPdfwPlayer >> gtBackActionFor: anAction [
	<gtAction>
	^(anAction button)
		icon: BrGlamorousVectorIcons left;
		label: 'Back';
		tooltip: 'Go back to the state before the last command';
		priority: 2;
		action: [self stepBack]
]

{ #category : 'views' }
GtPdfwPlayer >> gtCommandsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Commands';
		question: 'Which commands of the current page ran, which bytes and operators did each write, and which come next?';
		priority: 10;
		object: [execution];
		view: #gtCommandsFor:;
		updateWhen: [GtPdfwPlayerStepped] in: announcer
]

{ #category : 'views' }
GtPdfwPlayer >> gtContentBytesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Content bytes';
		question: 'Which decoded content has the current page so far, and which bytes did the last command write?';
		priority: 20;
		object: [execution];
		view: #gtContentBytesFor:;
		updateWhen: [GtPdfwPlayerStepped] in: announcer
]

{ #category : 'actions' }
GtPdfwPlayer >> gtEndOfPageActionFor: anAction [
	<gtAction>
	^(anAction button)
		icon: BrGlamorousVectorIcons down;
		label: 'End of page';
		tooltip: 'Execute the commands up to and including the next end page';
		priority: 3;
		action: [self runToEndOfPage]
]

{ #category : 'views' }
GtPdfwPlayer >> gtGraphicsStateFor: aView [
	<gtView>
	^(aView forward)
		title: 'Graphics state';
		question: 'Which graphics state is in effect, as the writer tracks it?';
		priority: 30;
		object: [execution];
		view: #gtGraphicsStateFor:;
		updateWhen: [GtPdfwPlayerStepped] in: announcer
]

{ #category : 'views' }
GtPdfwPlayer >> gtObjectsWrittenFor: aView [
	<gtView>
	^(aView forward)
		title: 'Objects written';
		question: 'Which PDF objects have been written so far?';
		priority: 40;
		object: [execution];
		view: #gtObjectsWrittenFor:;
		updateWhen: [GtPdfwPlayerStepped] in: announcer
]

{ #category : 'views' }
GtPdfwPlayer >> gtPagePreviewFor: aView [
	<gtView>
	^(aView forward)
		title: 'Page preview';
		question: 'What does the current page look like so far, with the next command outlined?';
		priority: 15;
		object: [execution];
		view: #gtPagePreviewFor:;
		updateWhen: [GtPdfwPlayerStepped] in: announcer
]

{ #category : 'actions' }
GtPdfwPlayer >> gtRestartActionFor: anAction [
	<gtAction>
	^(anAction button)
		icon: BrGlamorousVectorIcons refresh;
		label: 'Restart';
		tooltip: 'Start again before the first command';
		priority: 4;
		action: [self restart]
]

{ #category : 'actions' }
GtPdfwPlayer >> gtStepActionFor: anAction [
	<gtAction>
	^(anAction button)
		icon: BrGlamorousVectorIcons over;
		label: 'Step';
		tooltip: 'Execute the next command';
		priority: 1;
		action: [self step]
]

{ #category : 'private' }
GtPdfwPlayer >> newExecution [
	^GtPdfwExecution
		inMemorySource: (GtPdfwListCommandSource commands: commands
				problems: problems)
		mode: GtPdfwReadableMode new
		recording: GtPdfwRecordAll new
]

{ #category : 'printing' }
GtPdfwPlayer >> printOn: aStream [
	aStream
		nextPutAll: 'player, ';
		print: commands size;
		nextPutAll: ' commands, next ';
		print: execution nextIndex
]

{ #category : 'stepping' }
GtPdfwPlayer >> restart [
	execution := self newExecution.
	self announceStepped
]

{ #category : 'stepping' }
GtPdfwPlayer >> runTo: anIndex [
	execution runTo: anIndex.
	self announceStepped
]

{ #category : 'stepping' }
GtPdfwPlayer >> runToEndOfPage [
	execution runToEndOfPage.
	self announceStepped
]

{ #category : 'initialization' }
GtPdfwPlayer >> setScript: aScript [
	commands := aScript commands.
	problems := aScript problems.
	announcer := Announcer new.
	execution := self newExecution
]

{ #category : 'stepping' }
GtPdfwPlayer >> step [
	execution step.
	self announceStepped
]

{ #category : 'stepping' }
GtPdfwPlayer >> stepBack [
	"WRITER.md §W10.3: a new execution up to the command before the last one executed; the list and the writer are deterministic"
	| target |
	execution nextIndex = 1 ifTrue: [^self].
	target := execution nextIndex - 2.
	execution := self newExecution.
	execution runTo: target.
	self announceStepped
]
