"
I am a small LZW encoder for the examples (PDF 32000-1 §7.4.4.2): I write a clear code first, grow the code width as a decoder with my /EarlyChange expects, clear a full table or, when told so, keep it full, and end with the end code.
"
Class {
	#name : 'GtPdfiLzwExampleEncoder',
	#superclass : 'Object',
	#instVars : [
		'earlyChange',
		'codes',
		'emitted',
		'dictionary',
		'nextCode',
		'clearsFullTable'
	],
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'instance creation' }
GtPdfiLzwExampleEncoder class >> earlyChange: anInteger [
	^self earlyChange: anInteger clearsFullTable: true
]

{ #category : 'instance creation' }
GtPdfiLzwExampleEncoder class >> earlyChange: anInteger clearsFullTable: aBoolean [
	^self new setEarlyChange: anInteger clearsFullTable: aBoolean
]

{ #category : 'encoding' }
GtPdfiLzwExampleEncoder >> add: aByteArray [
	"PDF 32000-1 §7.4.4.2: a full table takes no more entries; an encoder may clear it before the decoder would need a 13-bit code"
	nextCode = 4096 ifTrue: [^self].
	dictionary at: aByteArray put: nextCode.
	nextCode := nextCode + 1.
	(nextCode = 4096 and: [clearsFullTable]) ifTrue: [self emitClear]
]

{ #category : 'accessing' }
GtPdfiLzwExampleEncoder >> codes [
	^codes
]

{ #category : 'encoding' }
GtPdfiLzwExampleEncoder >> emit: aCode [
	codes addLast: aCode -> self width.
	emitted := emitted + 1
]

{ #category : 'encoding' }
GtPdfiLzwExampleEncoder >> emitClear [
	self emit: 256.
	dictionary := Dictionary new.
	0 to: 255 do: [:byte | dictionary at: (ByteArray with: byte) put: byte].
	nextCode := 258.
	emitted := 0
]

{ #category : 'encoding' }
GtPdfiLzwExampleEncoder >> encode: aByteArray [
	| current |
	self emitClear.
	current := #[].
	aByteArray do: 
			[:byte |
			| extended |
			extended := current , (ByteArray with: byte).
			(dictionary includesKey: extended)
				ifTrue: [current := extended]
				ifFalse: 
					[self emit: (dictionary at: current).
					self add: extended.
					current := ByteArray with: byte]].
	current isEmpty ifFalse: [self emit: (dictionary at: current)].
	self emit: 257.
	^self packedCodes
]

{ #category : 'encoding' }
GtPdfiLzwExampleEncoder >> packedCodes [
	"Codes most significant bit first, the last byte padded with zero bits"
	| out buffer count |
	out := WriteStream on: ByteArray new.
	buffer := 0.
	count := 0.
	codes do: 
			[:each |
			buffer := (buffer bitShift: each value) bitOr: each key.
			count := count + each value.
			[count >= 8] whileTrue: 
					[count := count - 8.
					out nextPut: ((buffer bitShift: count negated) bitAnd: 255).
					buffer := buffer bitAnd: (1 bitShift: count) - 1]].
	count > 0
		ifTrue: [out nextPut: ((buffer bitShift: 8 - count) bitAnd: 255)].
	^out contents
]

{ #category : 'initialization' }
GtPdfiLzwExampleEncoder >> setEarlyChange: anInteger clearsFullTable: aBoolean [
	earlyChange := anInteger.
	clearsFullTable := aBoolean.
	codes := OrderedCollection new.
	emitted := 0.
	dictionary := Dictionary new.
	nextCode := 258
]

{ #category : 'encoding' }
GtPdfiLzwExampleEncoder >> width [
	"The decoder's table is one entry behind: it adds an entry for every code after the first since the last clear"
	| size width |
	size := 258 + (emitted - 1 max: 0) min: 4096.
	width := 9.
	[width < 12 and: [size + earlyChange >= (1 bitShift: width)]]
		whileTrue: [width := width + 1].
	^width
]
