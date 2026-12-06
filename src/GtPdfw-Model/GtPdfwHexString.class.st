"
I am a PDF hexadecimal string, used for glyph codes and the file identifier.
"
Class {
	#name : 'GtPdfwHexString',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'bytes'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwHexString class >> bytes: aByteArray [
	^self new setBytes: aByteArray asByteArray copy
]

{ #category : 'accessing' }
GtPdfwHexString >> bytes [
	^bytes copy
]

{ #category : 'initialization' }
GtPdfwHexString >> setBytes: aByteArray [
	bytes := aByteArray
]

{ #category : 'writing' }
GtPdfwHexString >> writeOn: aByteSink [
	aByteSink nextPut: 16r3C.
	bytes do: [:each | aByteSink nextPutHex: each].
	aByteSink nextPut: 16r3E
]
