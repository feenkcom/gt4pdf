"
I am the halt an execution signals before its first command when it is debugged. In the GT debugger my actions Next command and End of page step over the execution's own context until it has executed the next command or the next end page.
"
Class {
	#name : 'GtPdfwCommandHalt',
	#superclass : 'Halt',
	#instVars : [
		'execution'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'signalling' }
GtPdfwCommandHalt class >> signalFor: anExecution [
	^(self new)
		setExecution: anExecution;
		signal: 'GtPdfw execution halted before command '
					, anExecution nextIndex printString
]

{ #category : 'stepping' }
GtPdfwCommandHalt >> endOfPageIn: aDebugSession [
	"WRITER.md §W10.5: commands up to the end of the page, stopping as Next command does"
	(execution isFinished
		or: [self isStoppedOnAnotherExceptionIn: aDebugSession]) ifTrue: [^self].
	
	[self stepCommandIn: aDebugSession.
	execution isFinished or: 
			[execution currentCommand isEndPage
				or: [self isStoppedOnAnotherExceptionIn: aDebugSession]]]
			whileFalse.
	self keepActionsIn: aDebugSession
]

{ #category : 'accessing' }
GtPdfwCommandHalt >> execution [
	^execution
]

{ #category : 'stepping' }
GtPdfwCommandHalt >> executionContextIn: aDebugSession [
	^aDebugSession interruptedContext
		findContextSuchThat: [:each | each receiver == execution]
]

{ #category : 'actions' }
GtPdfwCommandHalt >> gtEndOfPageFor: anAction inContext: aPhlowActionContext [
	<gtStackAction>
	execution isFinished ifTrue: [^anAction noAction].
	^(anAction button)
		label: 'End of page';
		icon: BrGlamorousVectorIcons down;
		priority: 2;
		id: #'gtpdfw-halt-end-of-page';
		tooltip: 'Execute the commands of the PDF execution up to the end of the page';
		action: 
				[self endOfPageIn: aPhlowActionContext currentDebuggingSession.
				self updateDebuggerIn: aPhlowActionContext]
]

{ #category : 'actions' }
GtPdfwCommandHalt >> gtNextCommandFor: anAction inContext: aPhlowActionContext [
	<gtStackAction>
	execution isFinished ifTrue: [^anAction noAction].
	^(anAction button)
		label: 'Next command';
		icon: BrGlamorousVectorIcons over;
		priority: 1;
		id: #'gtpdfw-halt-next-command';
		tooltip: 'Execute the next command of the PDF execution';
		action: 
				[self nextCommandIn: aPhlowActionContext currentDebuggingSession.
				self updateDebuggerIn: aPhlowActionContext]
]

{ #category : 'stepping' }
GtPdfwCommandHalt >> isStoppedOnAnotherExceptionIn: aDebugSession [
	^aDebugSession exception notNil and: [aDebugSession exception ~~ self]
]

{ #category : 'stepping' }
GtPdfwCommandHalt >> keepActionsIn: aDebugSession [
	"GtDebugSession forgets its exception at every other step; the halt sets itself again, once per action, so that its actions stay in the toolbar"
	aDebugSession exception ifNil: [aDebugSession exception: self]
]

{ #category : 'stepping' }
GtPdfwCommandHalt >> nextCommandIn: aDebugSession [
	"WRITER.md §W10.5: one more command, unless the session stopped on an exception the debugger captured (stepping further would resume it)"
	(execution isFinished
		or: [self isStoppedOnAnotherExceptionIn: aDebugSession]) ifTrue: [^self].
	self stepCommandIn: aDebugSession.
	self keepActionsIn: aDebugSession
]

{ #category : 'initialization' }
GtPdfwCommandHalt >> setExecution: anExecution [
	execution := anExecution
]

{ #category : 'stepping' }
GtPdfwCommandHalt >> stepCommandIn: aDebugSession [
	"Step over the execution's own context until it has executed one more command, or until a step stops on an exception the debugger captured"
	| start |
	start := execution nextIndex.
	
	[aDebugSession stepOver: (self executionContextIn: aDebugSession).
	execution isFinished
		or: [execution nextIndex > start or: [aDebugSession exception notNil]]]
			whileFalse
]

{ #category : 'actions' }
GtPdfwCommandHalt >> updateDebuggerIn: aPhlowActionContext [
	aPhlowActionContext currentDebugger actOnDebugActionExecuted
]
