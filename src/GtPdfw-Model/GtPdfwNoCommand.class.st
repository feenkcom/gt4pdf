"
I am the command before the first and after the last one of an execution; executing me finishes it.
"
Class {
	#name : 'GtPdfwNoCommand',
	#superclass : 'GtPdfwCommand',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoCommand >> description [
	^'no command'
]

{ #category : 'executing' }
GtPdfwNoCommand >> executeIn: anExecution [
	anExecution finishTarget
]

{ #category : 'executing' }
GtPdfwNoCommand >> executeOn: aTarget [
	
]

{ #category : 'executing' }
GtPdfwNoCommand >> whenNextIn: anExecution [
	anExecution finishTarget
]
