"
I am the /ASCIIHexDecode filter (PDF 32000-1 §7.4.2): pairs of hexadecimal digits, whitespace ignored, > as the end, an odd final digit followed by an implied 0.
"
Class {
	#name : 'GtPdfiAsciiHexFilter',
	#superclass : 'GtPdfiDecodingFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiAsciiHexFilter class >> filterName [
	^'ASCIIHexDecode'
]

{ #category : 'decoding' }
GtPdfiAsciiHexFilter >> bytesFromDigits: aCollection [
	"PDF 32000-1 §7.4.2: an odd final digit is followed by an implied 0"
	| bytes |
	aCollection size odd ifTrue: [aCollection addLast: 0].
	bytes := ByteArray new: aCollection size // 2.
	1 to: bytes size
		do: 
			[:index |
			bytes at: index
				put: (aCollection at: 2 * index - 1) * 16 + (aCollection at: 2 * index)].
	^bytes
]

{ #category : 'decoding' }
GtPdfiAsciiHexFilter >> decodeBytes: aByteArray [
	"PDF 32000-1 §7.4.2: pairs of hexadecimal digits, whitespace is ignored and > ends the data"
	| digits |
	digits := OrderedCollection new.
	aByteArray doWithIndex: 
			[:byte :index |
			byte = 62 ifTrue: [^self bytesFromDigits: digits].
			(self isWhitespace: byte)
				ifFalse: [digits addLast: (self digitOf: byte at: index)]].
	^self bytesFromDigits: digits
]

{ #category : 'decoding' }
GtPdfiAsciiHexFilter >> digitOf: aByte at: anIndex [
	| digit |
	digit := '0123456789ABCDEF' indexOf: (Character value: aByte) asUppercase.
	digit = 0
		ifTrue: 
			[^self fail: (self describeByte: aByte at: anIndex)
						, ' is not a hexadecimal digit'].
	^digit - 1
]
