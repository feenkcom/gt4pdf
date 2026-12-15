"
I am the command before the first and after the last one of an execution; executing me finishes it.
"
Class {
	#name : 'GtPdfwNoCommand',
	#superclass : 'GtPdfwCommand',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'executing' }
GtPdfwNoCommand >> becomeNextIn: anExecution [
	anExecution finishTarget
]

{ #category : 'accessing' }
GtPdfwNoCommand >> description [
	^'no command'
]

{ #category : 'printing' }
GtPdfwNoCommand >> errorMessageSuffix [
	^''
]

{ #category : 'executing' }
GtPdfwNoCommand >> executeOn: aTarget [
	
]

{ #category : 'executing' }
GtPdfwNoCommand >> stepIn: anExecution [
	anExecution finishTarget
]
