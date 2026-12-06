"
I am a command of an execution that has not run yet, as its Commands view lists it.
"
Class {
	#name : 'GtPdfwPendingEntry',
	#superclass : 'Object',
	#instVars : [
		'label',
		'command'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPendingEntry class >> label: aString command: aCommand [
	^self new setLabel: aString command: aCommand
]

{ #category : 'accessing' }
GtPdfwPendingEntry >> command [
	^command
]

{ #category : 'accessing' }
GtPdfwPendingEntry >> index [
	^label
]

{ #category : 'printing' }
GtPdfwPendingEntry >> intervalText [
	^''
]

{ #category : 'printing' }
GtPdfwPendingEntry >> objectsText [
	^''
]

{ #category : 'accessing' }
GtPdfwPendingEntry >> operators [
	^#()
]

{ #category : 'printing' }
GtPdfwPendingEntry >> printOn: aStream [
	aStream
		nextPutAll: label;
		space;
		nextPutAll: command description
]

{ #category : 'initialization' }
GtPdfwPendingEntry >> setLabel: aString command: aCommand [
	label := aString.
	command := aCommand
]

{ #category : 'accessing' }
GtPdfwPendingEntry >> spawned [
	^command
]
