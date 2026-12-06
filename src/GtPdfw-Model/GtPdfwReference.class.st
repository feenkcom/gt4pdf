"
I am a reference to an indirect object (N 0 R); the file writer answers me when it reserves a number.
"
Class {
	#name : 'GtPdfwReference',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'number'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwReference class >> number: anInteger [
	^self new setNumber: anInteger
]

{ #category : 'writing' }
GtPdfwReference >> addAsInfoTo: aTrailerDictionary [
	aTrailerDictionary at: 'Info' put: self
]

{ #category : 'accessing' }
GtPdfwReference >> number [
	^number
]

{ #category : 'initialization' }
GtPdfwReference >> setNumber: anInteger [
	number := anInteger
]

{ #category : 'writing' }
GtPdfwReference >> writeOn: aByteSink [
	aByteSink nextPutAscii: number printString , ' 0 R'
]
