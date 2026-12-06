"
I am the halt policy of a debugged execution: it halts once, before its first command.
"
Class {
	#name : 'GtPdfwHaltBeforeFirstCommand',
	#superclass : 'GtPdfwHaltPolicy',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwHaltBeforeFirstCommand >> description [
	^'halt before the first command'
]

{ #category : 'testing' }
GtPdfwHaltBeforeFirstCommand >> haltsBefore: anExecution [
	^anExecution nextIndex = 1
]
