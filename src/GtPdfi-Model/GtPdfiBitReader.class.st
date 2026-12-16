"
I read codes of a given bit width from a byte array, most significant bit first, as LZWDecode needs them.
"
Class {
	#name : 'GtPdfiBitReader',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'position'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiBitReader class >> on: aByteArray [
	^self new setBytes: aByteArray
]

{ #category : 'reading' }
GtPdfiBitReader >> hasBits: anInteger [
	^position + anInteger <= (bytes size * 8)
]

{ #category : 'reading' }
GtPdfiBitReader >> next: aWidth [
	"Bits are read most significant first"
	| value remaining |
	value := 0.
	remaining := aWidth.
	[remaining > 0] whileTrue: 
			[| available taken |
			available := 8 - (position \\ 8).
			taken := available min: remaining.
			value := (value bitShift: taken)
						bitOr: (((bytes at: position // 8 + 1) bitShift: taken - available)
								bitAnd: (1 bitShift: taken) - 1).
			position := position + taken.
			remaining := remaining - taken].
	^value
]

{ #category : 'initialization' }
GtPdfiBitReader >> setBytes: aByteArray [
	bytes := aByteArray.
	position := 0
]
