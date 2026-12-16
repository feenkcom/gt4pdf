"
I am the /RunLengthDecode filter (PDF 32000-1 §7.4.5): literal runs and repeat runs, ended by the length byte 128.
"
Class {
	#name : 'GtPdfiRunLengthFilter',
	#superclass : 'GtPdfiDecodingFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiRunLengthFilter class >> filterName [
	^'RunLengthDecode'
]

{ #category : 'decoding' }
GtPdfiRunLengthFilter >> decodeBytes: aByteArray [
	"PDF 32000-1 §7.4.5: a length byte 0 to 127 copies the next length + 1 bytes, 129 to 255 repeats the next byte 257 - length times, and 128 ends the data"
	| out index |
	out := WriteStream on: (ByteArray new: aByteArray size * 2).
	index := 1.
	[index <= aByteArray size] whileTrue: 
			[| length |
			length := aByteArray at: index.
			length = 128 ifTrue: [^out contents].
			length < 128
				ifTrue: 
					[index + length + 1 > aByteArray size
						ifTrue: 
							[^self
								fail: 'the run of ' , (length + 1) printString , ' bytes at offset '
										, (index - 1) printString , ' goes past the end of the data'].
					out nextPutAll: (aByteArray copyFrom: index + 1 to: index + length + 1).
					index := index + length + 2]
				ifFalse: 
					[index = aByteArray size
						ifTrue: 
							[^self fail: 'the repeated run at offset ' , (index - 1) printString
										, ' has no byte to repeat'].
					out next: 257 - length put: (aByteArray at: index + 1).
					index := index + 2]].
	^out contents
]
