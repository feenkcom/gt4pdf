"
I am the old-space size and free old space at one point of an export.
"
Class {
	#name : 'GtPdfwMemorySample',
	#superclass : 'Object',
	#instVars : [
		'label',
		'oldSpace',
		'freeOldSpace'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwMemorySample class >> label: aString oldSpace: anInteger freeOldSpace: anotherInteger [
	^self new setLabel: aString oldSpace: anInteger freeOldSpace: anotherInteger
]

{ #category : 'accessing' }
GtPdfwMemorySample >> freeOldSpace [
	^freeOldSpace
]

{ #category : 'accessing' }
GtPdfwMemorySample >> label [
	^label
]

{ #category : 'accessing' }
GtPdfwMemorySample >> oldSpace [
	^oldSpace
]

{ #category : 'printing' }
GtPdfwMemorySample >> printOn: aStream [
	aStream
		nextPutAll: label;
		nextPutAll: ': old space ';
		print: oldSpace;
		nextPutAll: ', free ';
		print: freeOldSpace
]

{ #category : 'initialization' }
GtPdfwMemorySample >> setLabel: aString oldSpace: anInteger freeOldSpace: anotherInteger [
	label := aString.
	oldSpace := anInteger.
	freeOldSpace := anotherInteger
]

{ #category : 'accessing' }
GtPdfwMemorySample >> usedOldSpace [
	^oldSpace - freeOldSpace
]
