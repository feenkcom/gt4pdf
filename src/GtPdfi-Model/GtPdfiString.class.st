"
I represent a PDF string as its bytes and print them in hex form. GtPdfiLiteralString and GtPdfiHexString record how the parser found the string written, while strings from the backend dump and inline image data are plain instances of me. Text operators show me, and CMaps read codes and Unicode text from me.
"
Class {
	#name : 'GtPdfiString',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'bytes'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiString class >> bytes: aByteArray [
	^self bytes: aByteArray range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiString class >> bytes: aByteArray range: aRange [
	^self new setBytes: aByteArray range: aRange
]

{ #category : 'text map' }
GtPdfiString >> addCMapCharTo: aTextMap destination: aValue [
	aValue addCMapTextTo: aTextMap code: self codeValue
]

{ #category : 'text map' }
GtPdfiString >> addCMapRangeFrom: anInteger to: aTextMap destination: aValue [
	"INSTRUCTIONS §7.8 rule 1: a range of more than 65536 codes is ignored"
	self codeValue - anInteger < 65536
		ifTrue: 
			[anInteger to: self codeValue
				do: 
					[:each |
					aValue
						addCMapRangeTextTo: aTextMap
						code: each
						offset: each - anInteger]]
]

{ #category : 'text map' }
GtPdfiString >> addCMapRangeTextTo: aTextMap code: anInteger offset: anOffset [
	aTextMap putCode: anInteger
		utf16: (self bytesWithLastUnitIncreasedBy: anOffset)
]

{ #category : 'text map' }
GtPdfiString >> addCMapRangeTo: aTextMap high: aValue destination: anotherValue [
	bytes isEmpty
		ifFalse: 
			[aValue
				addCMapRangeFrom: self codeValue
				to: aTextMap
				destination: anotherValue]
]

{ #category : 'text map' }
GtPdfiString >> addCMapTextTo: aTextMap code: anInteger [
	aTextMap putCode: anInteger utf16: bytes
]

{ #category : 'content' }
GtPdfiString >> addStringsTo: aCollection [
	aCollection add: self
]

{ #category : 'accessing' }
GtPdfiString >> bytes [
	^bytes
]

{ #category : 'text map' }
GtPdfiString >> bytesWithLastUnitIncreasedBy: anInteger [
	"INSTRUCTIONS §7.8 rule 1: the last UTF-16 unit grows by the offset, modulo 65536"
	| unit increased |
	bytes size < 2 ifTrue: [^bytes].
	unit := (((bytes at: bytes size - 1) bitShift: 8) + bytes last + anInteger)
				\\ 65536.
	increased := bytes copy.
	increased
		at: increased size - 1 put: (unit bitShift: -8);
		at: increased size put: (unit bitAnd: 255).
	^increased
]

{ #category : 'text map' }
GtPdfiString >> codeValue [
	^GtPdfiCodespace valueOf: bytes
]

{ #category : 'diff' }
GtPdfiString >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithString: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiString >> diffWithString: aString at: aPath in: anObjectDiff [
	^anObjectDiff compareBytesOf: aString with: self at: aPath
]

{ #category : 'accessing' }
GtPdfiString >> hex [
	^bytes hex
]

{ #category : 'accessing' }
GtPdfiString >> kindName [
	^'string'
]

{ #category : 'accessing' }
GtPdfiString >> latin1String [
	^bytes asString
]

{ #category : 'printing' }
GtPdfiString >> printKeyOn: aStream [
	aStream
		nextPut: $<;
		nextPutAll: self hex;
		nextPut: $>
]

{ #category : 'printing' }
GtPdfiString >> printPdfOn: aStream [
	aStream
		nextPut: $<;
		nextPutAll: self hex;
		nextPut: $>
]

{ #category : 'initialization' }
GtPdfiString >> setBytes: aByteArray range: aRange [
	self setRange: aRange.
	bytes := aByteArray
]

{ #category : 'content' }
GtPdfiString >> showFor: anOperation with: anInterpreter [
	anInterpreter showString: self for: anOperation
]
