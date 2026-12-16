"
I am the /ASCII85Decode filter (PDF 32000-1 §7.4.3): groups of five base-85 digits, z for four zero bytes, whitespace ignored (also inside a group and between ~ and >), ~> as the end and a final partial group. A final group of a single digit gives no byte: like MuPDF I ignore it, keep the bytes before it and report the problem.
"
Class {
	#name : 'GtPdfiAscii85Filter',
	#superclass : 'GtPdfiDecodingFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiAscii85Filter class >> filterName [
	^'ASCII85Decode'
]

{ #category : 'decoding' }
GtPdfiAscii85Filter >> add: aByte at: anIndex group: aCollection on: aStream [
	(self isWhitespace: aByte) ifTrue: [^self].
	aByte = 122
		ifTrue: [^self zeroGroupAt: anIndex group: aCollection on: aStream].
	(aByte between: 33 and: 117)
		ifFalse: 
			[^self
				fail: (self describeByte: aByte at: anIndex) , ' is not a base-85 digit'].
	aCollection addLast: aByte - 33.
	aCollection size = 5
		ifTrue: 
			[aStream nextPutAll: (self bytesOfGroup: aCollection at: anIndex).
			aCollection removeAll]
]

{ #category : 'decoding' }
GtPdfiAscii85Filter >> bytesOfGroup: aCollection at: anIndex [
	| value |
	value := aCollection inject: 0 into: [:sum :digit | sum * 85 + digit].
	value > 16rFFFFFFFF
		ifTrue: 
			[^self fail: 'the group ending at offset ' , (anIndex - 1) printString
						, ' is greater than 2^32 - 1'].
	^ByteArray
		with: (value bitShift: -24)
		with: ((value bitShift: -16) bitAnd: 255)
		with: ((value bitShift: -8) bitAnd: 255)
		with: (value bitAnd: 255)
]

{ #category : 'decoding' }
GtPdfiAscii85Filter >> decodeBytes: aByteArray [
	"PDF 32000-1 §7.4.3: five digits ! to u give four bytes, z gives four zero bytes, whitespace is ignored and ~> ends the data"
	| out group index |
	out := WriteStream on: (ByteArray new: aByteArray size).
	group := OrderedCollection new.
	index := 1.
	[index <= aByteArray size] whileTrue: 
			[| byte |
			byte := aByteArray at: index.
			byte = 126
				ifTrue: 
					[^self
						endAt: index
						in: aByteArray
						group: group
						on: out].
			self
				add: byte
				at: index
				group: group
				on: out.
			index := index + 1].
	^self finishGroup: group at: index on: out
]

{ #category : 'decoding' }
GtPdfiAscii85Filter >> endAt: anIndex in: aByteArray group: aCollection on: aStream [
	"PDF 32000-1 §7.4.3: white-space is ignored, also between ~ and >"
	| next |
	next := anIndex + 1.
	[next <= aByteArray size and: [self isWhitespace: (aByteArray at: next)]]
		whileTrue: [next := next + 1].
	(aByteArray at: next ifAbsent: [0]) = 62
		ifFalse: 
			[^self
				fail: '~ at offset ' , (anIndex - 1) printString , ' is not followed by >'].
	^self finishGroup: aCollection at: anIndex on: aStream
]

{ #category : 'decoding' }
GtPdfiAscii85Filter >> finishGroup: aCollection at: anIndex on: aStream [
	"PDF 32000-1 §7.4.3: a final partial group of n digits is padded with u and gives n - 1 bytes. A single digit gives none: MuPDF drops it and keeps the data"
	| count |
	count := aCollection size.
	count = 0 ifTrue: [^aStream contents].
	count = 1
		ifTrue: 
			[self
				report: 'the final group has a single digit, which gives no byte and is ignored'.
			^aStream contents].
	[aCollection size < 5] whileTrue: [aCollection addLast: 84].
	aStream
		nextPutAll: ((self bytesOfGroup: aCollection at: anIndex) first: count - 1).
	^aStream contents
]

{ #category : 'decoding' }
GtPdfiAscii85Filter >> zeroGroupAt: anIndex group: aCollection on: aStream [
	"PDF 32000-1 §7.4.3: z stands for a whole group of zeros, never for part of one"
	aCollection isEmpty
		ifFalse: 
			[^self
				fail: 'z at offset ' , (anIndex - 1) printString , ' is inside a group'].
	aStream nextPutAll: #[0 0 0 0]
]
