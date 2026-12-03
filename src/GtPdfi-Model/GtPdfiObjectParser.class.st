"
I parse PDF object syntax from a byte source at a given offset into GtPdfiValue instances: numbers, references, names, literal and hex strings, arrays, dictionaries, booleans and null. I signal GtPdfiParseFailure, with the position, on bytes I cannot parse.
"
Class {
	#name : 'GtPdfiObjectParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'bytes',
		'position'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiObjectParser class >> on: aByteSource [
	^self new setSource: aByteSource
]

{ #category : 'scanning' }
GtPdfiObjectParser >> atEnd [
	^position >= bytes size
]

{ #category : 'scanning' }
GtPdfiObjectParser >> byteAt: anOffset [
	^(anOffset >= 0 and: [anOffset < bytes size])
		ifTrue: [bytes at: anOffset + 1]
		ifFalse: [-1]
]

{ #category : 'parsing' }
GtPdfiObjectParser >> bytesFromNibbles: aByteArray [
	"PDF 32000-1 §7.3.4.3: an odd number of digits is read as if followed by 0"
	| nibbles result |
	nibbles := aByteArray size odd
				ifTrue: [aByteArray copyWith: 0]
				ifFalse: [aByteArray].
	result := ByteArray new: nibbles size // 2.
	1 to: result size
		do: 
			[:index |
			result at: index
				put: (nibbles at: index * 2 - 1) * 16 + (nibbles at: index * 2)].
	^result
]

{ #category : 'parsing' }
GtPdfiObjectParser >> escapedByte: aByte [
	aByte = $n asInteger ifTrue: [^10].
	aByte = $r asInteger ifTrue: [^13].
	aByte = $t asInteger ifTrue: [^9].
	aByte = $b asInteger ifTrue: [^8].
	aByte = $f asInteger ifTrue: [^12].
	^aByte
]

{ #category : 'scanning' }
GtPdfiObjectParser >> failure: aString [
	^(GtPdfiParseFailure new)
		position: position;
		signal: aString
]

{ #category : 'byte classes' }
GtPdfiObjectParser >> hexValue: aByte [
	(aByte between: 48 and: 57) ifTrue: [^aByte - 48].
	(aByte between: 65 and: 70) ifTrue: [^aByte - 55].
	^aByte - 87
]

{ #category : 'numbers' }
GtPdfiObjectParser >> integerValueOf: aString [
	| magnitude |
	magnitude := (self unsignedPartOf: aString) asNumber.
	^aString first = $- ifTrue: [magnitude negated] ifFalse: [magnitude]
]

{ #category : 'byte classes' }
GtPdfiObjectParser >> isDelimiter: aByte [
	^#(40 41 60 62 91 93 123 125 47 37) includes: aByte
]

{ #category : 'parsing' }
GtPdfiObjectParser >> isDictionaryEndAt: anOffset [
	^(self byteAt: anOffset) = $> asInteger
		and: [(self byteAt: anOffset + 1) = $> asInteger]
]

{ #category : 'byte classes' }
GtPdfiObjectParser >> isHexDigit: aByte [
	^(aByte between: 48 and: 57)
		or: [(aByte between: 65 and: 70) or: [aByte between: 97 and: 102]]
]

{ #category : 'parsing' }
GtPdfiObjectParser >> isNameEscapeAt: anOffset [
	^(self byteAt: anOffset) = $# asInteger and: 
			[(self isHexDigit: (self byteAt: anOffset + 1))
				and: [self isHexDigit: (self byteAt: anOffset + 2)]]
]

{ #category : 'byte classes' }
GtPdfiObjectParser >> isNumberStart: aByte [
	^(aByte between: 48 and: 57) or: 
			[aByte = $+ asInteger or: [aByte = $- asInteger or: [aByte = $. asInteger]]]
]

{ #category : 'numbers' }
GtPdfiObjectParser >> isNumberToken: aString [
	| body |
	body := self unsignedPartOf: aString.
	^(body anySatisfy: [:each | each isDigit]) and: 
			[(body allSatisfy: [:each | each isDigit or: [each = $.]])
				and: [(body occurrencesOf: $.) <= 1]]
]

{ #category : 'byte classes' }
GtPdfiObjectParser >> isOctalDigit: aByte [
	^aByte between: 48 and: 55
]

{ #category : 'byte classes' }
GtPdfiObjectParser >> isRegular: aByte [
	^aByte >= 0
		and: [(self isWhitespace: aByte) not and: [(self isDelimiter: aByte) not]]
]

{ #category : 'numbers' }
GtPdfiObjectParser >> isUnsignedIntegerToken: aString [
	^aString notEmpty and: [aString allSatisfy: [:each | each isDigit]]
]

{ #category : 'byte classes' }
GtPdfiObjectParser >> isWhitespace: aByte [
	^aByte = 32 or: 
			[aByte = 10
				or: [aByte = 13 or: [aByte = 9 or: [aByte = 12 or: [aByte = 0]]]]]
]

{ #category : 'parsing' }
GtPdfiObjectParser >> numberFrom: aStart token: aString [
	(self isNumberToken: aString)
		ifFalse: 
			[position := aStart.
			^self failure: 'invalid number ' , aString].
	^(aString includes: $.)
		ifTrue: 
			[GtPdfiReal value: (self realValueOf: aString)
				range: (self rangeFrom: aStart)]
		ifFalse: 
			[GtPdfiInteger value: (self integerValueOf: aString)
				range: (self rangeFrom: aStart)]
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseArray [
	| start items |
	start := position.
	position := position + 1.
	items := OrderedCollection new.
	
	[self skipWhitespaceAndComments.
	self atEnd ifTrue: [^self failure: 'unterminated array'].
	self peek = $] asInteger]
			whileFalse: [items add: self parseValue].
	position := position + 1.
	^GtPdfiArray items: items asArray range: (self rangeFrom: start)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseDictionary [
	| start associations |
	start := position.
	position := position + 2.
	associations := OrderedCollection new.
	
	[self skipWhitespaceAndComments.
	self atEnd ifTrue: [^self failure: 'unterminated dictionary'].
	self isDictionaryEndAt: position]
			whileFalse: 
				[self peek = $/ asInteger
					ifFalse: [^self failure: 'dictionary key is not a name'].
				associations add: self parseName -> self parseValue].
	position := position + 2.
	^GtPdfiDictionary associations: associations asArray
		range: (self rangeFrom: start)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseEscapeOn: aStream [
	| byte |
	self atEnd ifTrue: [^self].
	byte := self peek.
	position := position + 1.
	(self isOctalDigit: byte)
		ifTrue: [^self parseOctalEscapeStartingWith: byte on: aStream].
	byte = 13
		ifTrue: 
			[(self atEnd not and: [self peek = 10]) ifTrue: [position := position + 1].
			^self].
	byte = 10 ifTrue: [^self].
	aStream nextPut: (self escapedByte: byte)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseHexString [
	| start nibbles |
	start := position.
	position := position + 1.
	nibbles := WriteStream on: (ByteArray new: 32).
	
	[self atEnd ifTrue: [^self failure: 'unterminated hex string'].
	self peek = $> asInteger]
			whileFalse: 
				[(self isHexDigit: self peek)
					ifTrue: [nibbles nextPut: (self hexValue: self peek)]
					ifFalse: 
						[(self isWhitespace: self peek)
							ifFalse: [^self failure: 'invalid byte in hex string']].
				position := position + 1].
	position := position + 1.
	^GtPdfiHexString bytes: (self bytesFromNibbles: nibbles contents)
		range: (self rangeFrom: start)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseKeyword [
	| start token |
	start := position.
	token := self regularToken.
	token = 'true'
		ifTrue: [^GtPdfiBoolean value: true range: (self rangeFrom: start)].
	token = 'false'
		ifTrue: [^GtPdfiBoolean value: false range: (self rangeFrom: start)].
	token = 'null' ifTrue: [^GtPdfiNull range: (self rangeFrom: start)].
	position := start.
	^self failure: 'unexpected keyword ' , token
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseLiteralString [
	| start out depth |
	start := position.
	position := position + 1.
	out := WriteStream on: (ByteArray new: 32).
	depth := 1.
	
	[| byte |
	self atEnd ifTrue: [^self failure: 'unterminated literal string'].
	byte := self peek.
	position := position + 1.
	byte = $\ asInteger
		ifTrue: [self parseEscapeOn: out]
		ifFalse: 
			[byte = $( asInteger ifTrue: [depth := depth + 1].
			byte = $) asInteger ifTrue: [depth := depth - 1].
			depth > 0 ifTrue: [self putLiteralByte: byte on: out]].
	depth > 0]
			whileTrue.
	^GtPdfiLiteralString bytes: out contents range: (self rangeFrom: start)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseName [
	| start out |
	start := position.
	position := position + 1.
	out := WriteStream on: (ByteArray new: 16).
	[self atEnd not and: [self isRegular: self peek]] whileTrue: 
			[(self isNameEscapeAt: position)
				ifTrue: 
					[out nextPut: (self hexValue: (self byteAt: position + 1)) * 16
								+ (self hexValue: (self byteAt: position + 2)).
					position := position + 3]
				ifFalse: 
					[out nextPut: self peek.
					position := position + 1]].
	^GtPdfiName value: out contents asString range: (self rangeFrom: start)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseNumberOrReference [
	| start token |
	start := position.
	token := self regularToken.
	(self isUnsignedIntegerToken: token)
		ifTrue: [^self parseReferenceOrIntegerFrom: start token: token].
	^self numberFrom: start token: token
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseOctalEscapeStartingWith: aByte on: aStream [
	| value count |
	value := aByte - 48.
	count := 1.
	[count < 3 and: [self atEnd not and: [self isOctalDigit: self peek]]]
		whileTrue: 
			[value := value * 8 + (self peek - 48).
			position := position + 1.
			count := count + 1].
	aStream nextPut: (value bitAnd: 255)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseReferenceOrIntegerFrom: aStart token: aString [
	| generationToken |
	self skipWhitespaceAndComments.
	generationToken := self regularToken.
	(self isUnsignedIntegerToken: generationToken)
		ifTrue: 
			[self skipWhitespaceAndComments.
			self regularToken = 'R'
				ifTrue: 
					[^GtPdfiReference
						number: aString asNumber
						generation: generationToken asNumber
						range: (self rangeFrom: aStart)]].
	position := aStart + aString size.
	^GtPdfiInteger value: aString asNumber range: (self rangeFrom: aStart)
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseValue [
	| byte |
	self skipWhitespaceAndComments.
	self atEnd ifTrue: [^self failure: 'unexpected end of data'].
	byte := self peek.
	byte = $/ asInteger ifTrue: [^self parseName].
	byte = $( asInteger ifTrue: [^self parseLiteralString].
	byte = $< asInteger
		ifTrue: 
			[^(self byteAt: position + 1) = $< asInteger
				ifTrue: [self parseDictionary]
				ifFalse: [self parseHexString]].
	byte = $[ asInteger ifTrue: [^self parseArray].
	(self isNumberStart: byte) ifTrue: [^self parseNumberOrReference].
	(self isRegular: byte) ifTrue: [^self parseKeyword].
	^self failure: 'unexpected byte ' , byte printString
]

{ #category : 'parsing' }
GtPdfiObjectParser >> parseValueAt: anOffset [
	position := anOffset.
	^self parseValue
]

{ #category : 'scanning' }
GtPdfiObjectParser >> peek [
	^bytes at: position + 1
]

{ #category : 'accessing' }
GtPdfiObjectParser >> position [
	^position
]

{ #category : 'parsing' }
GtPdfiObjectParser >> putLiteralByte: aByte on: aStream [
	"INSTRUCTIONS §6.3: an unescaped EOL stays as it is, as MuPDF reads it (f16); PDF 32000-1 §7.3.4.2 would read CR and CRLF as LF"
	aStream nextPut: aByte
]

{ #category : 'scanning' }
GtPdfiObjectParser >> rangeFrom: aStart [
	^GtPdfiByteRange source: source start: aStart stop: position
]

{ #category : 'numbers' }
GtPdfiObjectParser >> realValueOf: aString [
	| body whole fraction magnitude |
	body := self unsignedPartOf: aString.
	whole := body copyUpTo: $..
	fraction := body copyAfter: $..
	magnitude := (whole ifEmpty: ['0']) asNumber
				+ ((fraction ifEmpty: ['0']) asNumber / (10 raisedTo: fraction size)).
	^(aString first = $- ifTrue: [magnitude negated] ifFalse: [magnitude])
		asFloat
]

{ #category : 'parsing' }
GtPdfiObjectParser >> regularToken [
	| start |
	start := position.
	[self atEnd not and: [self isRegular: self peek]]
		whileTrue: [position := position + 1].
	^(bytes copyFrom: start + 1 to: position) asString
]

{ #category : 'initialization' }
GtPdfiObjectParser >> setSource: aByteSource [
	source := aByteSource.
	bytes := aByteSource bytes.
	position := 0
]

{ #category : 'scanning' }
GtPdfiObjectParser >> skipComment [
	[self atEnd not and: [(self peek = 10 or: [self peek = 13]) not]]
		whileTrue: [position := position + 1]
]

{ #category : 'scanning' }
GtPdfiObjectParser >> skipWhitespaceAndComments [
	
	[self atEnd not
		and: [(self isWhitespace: self peek) or: [self peek = $% asInteger]]]
			whileTrue: 
				[self peek = $% asInteger
					ifTrue: [self skipComment]
					ifFalse: [position := position + 1]]
]

{ #category : 'accessing' }
GtPdfiObjectParser >> source [
	^source
]

{ #category : 'numbers' }
GtPdfiObjectParser >> unsignedPartOf: aString [
	^(aString notEmpty and: [aString first = $+ or: [aString first = $-]])
		ifTrue: [aString allButFirst]
		ifFalse: [aString]
]
