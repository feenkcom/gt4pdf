"
I am signalled when a command is executed where it is not valid, with the command and the reason.
"
Class {
	#name : 'GtPdfwCommandError',
	#superclass : 'Error',
	#instVars : [
		'command',
		'reason'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'signalling' }
GtPdfwCommandError class >> signalFor: aCommand reason: aString [
	^(self new)
		setCommand: aCommand reason: aString;
		signal
]

{ #category : 'accessing' }
GtPdfwCommandError >> command [
	^command
]

{ #category : 'accessing' }
GtPdfwCommandError >> messageText [
	^reason , command errorMessageSuffix
]

{ #category : 'accessing' }
GtPdfwCommandError >> reason [
	^reason
]

{ #category : 'initialization' }
GtPdfwCommandError >> setCommand: aCommand reason: aString [
	command := aCommand.
	reason := aString
]
