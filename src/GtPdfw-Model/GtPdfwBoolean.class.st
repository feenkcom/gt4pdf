"
I am a PDF boolean, true or false.
"
Class {
	#name : 'GtPdfwBoolean',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'value'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwBoolean class >> false [
	^self new setValue: false
]

{ #category : 'instance creation' }
GtPdfwBoolean class >> true [
	^self new setValue: true
]

{ #category : 'initialization' }
GtPdfwBoolean >> setValue: aBoolean [
	value := aBoolean
]

{ #category : 'accessing' }
GtPdfwBoolean >> value [
	^value
]

{ #category : 'writing' }
GtPdfwBoolean >> writeOn: aByteSink [
	aByteSink nextPutAscii: (value ifTrue: ['true'] ifFalse: ['false'])
]
