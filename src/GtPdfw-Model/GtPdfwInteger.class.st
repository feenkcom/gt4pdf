"
I am a PDF integer, written in decimal.
"
Class {
	#name : 'GtPdfwInteger',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'value'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwInteger class >> value: anInteger [
	^self new setValue: anInteger
]

{ #category : 'initialization' }
GtPdfwInteger >> setValue: anInteger [
	value := anInteger
]

{ #category : 'accessing' }
GtPdfwInteger >> value [
	^value
]

{ #category : 'writing' }
GtPdfwInteger >> writeOn: aByteSink [
	aByteSink nextPutAscii: value printString
]
