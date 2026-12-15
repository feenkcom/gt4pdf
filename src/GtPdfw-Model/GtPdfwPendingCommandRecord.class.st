"
I am a command of an execution that has not run yet, as its Commands view lists it next to the records of the commands that ran.
"
Class {
	#name : 'GtPdfwPendingCommandRecord',
	#superclass : 'Object',
	#instVars : [
		'label',
		'command'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPendingCommandRecord class >> label: aString command: aCommand [
	^self new setLabel: aString command: aCommand
]

{ #category : 'accessing' }
GtPdfwPendingCommandRecord >> command [
	^command
]

{ #category : 'accessing' }
GtPdfwPendingCommandRecord >> index [
	^label
]

{ #category : 'printing' }
GtPdfwPendingCommandRecord >> intervalText [
	^''
]

{ #category : 'printing' }
GtPdfwPendingCommandRecord >> objectsText [
	^''
]

{ #category : 'accessing' }
GtPdfwPendingCommandRecord >> operators [
	^#()
]

{ #category : 'printing' }
GtPdfwPendingCommandRecord >> printOn: aStream [
	aStream
		nextPutAll: label;
		space;
		nextPutAll: command description
]

{ #category : 'initialization' }
GtPdfwPendingCommandRecord >> setLabel: aString command: aCommand [
	label := aString.
	command := aCommand
]

{ #category : 'accessing' }
GtPdfwPendingCommandRecord >> spawned [
	^command
]
