"
I am the codespace of a font: the byte ranges that decide how the string of a text-showing operation is split into codes. I try the code lengths in increasing order and take the first that matches a range; a byte that matches none is a code of its own. The class side provides one-byte, two-byte and CMap codespaces.
"
Class {
	#name : 'GtPdfiCodespace',
	#superclass : 'Object',
	#instVars : [
		'ranges'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiCodespace class >> fromCMap: aByteSource [
	"INSTRUCTIONS §7.3: an embedded CMap without codespace ranges is read as one 2-byte range"
	| ranges |
	ranges := self
				rangesIn: (GtPdfiContentTokenizer on: aByteSource) operations.
	^ranges isEmpty ifTrue: [self twoByte] ifFalse: [self ranges: ranges]
]

{ #category : 'printing' }
GtPdfiCodespace class >> hexOf: aCode [
	^String streamContents: 
			[:stream |
			stream nextPut: $<.
			aCode
				do: [:each | stream nextPutAll: (each printPaddedWith: $0 to: 2 base: 16) asLowercase].
			stream nextPut: $>]
]

{ #category : 'instance creation' }
GtPdfiCodespace class >> oneByte [
	^self ranges: (Array with: #[0] -> #[255])
]

{ #category : 'instance creation' }
GtPdfiCodespace class >> ranges: aCollection [
	^self new setRanges: aCollection
]

{ #category : 'reading' }
GtPdfiCodespace class >> rangesIn: anOperationCollection [
	"PDF 32000-1 §9.7.6.2: the <low> <high> pairs between begincodespacerange and endcodespacerange"
	| ranges |
	ranges := OrderedCollection new.
	anOperationCollection do: 
			[:each |
			each name = 'endcodespacerange'
				ifTrue: 
					[1 to: each operands size - 1
						by: 2
						do: 
							[:index |
							| low high |
							low := (each operands at: index) bytes.
							high := (each operands at: index + 1) bytes.
							(low size = high size and: [low notEmpty])
								ifTrue: [ranges add: low -> high]]]].
	^ranges asArray
]

{ #category : 'instance creation' }
GtPdfiCodespace class >> twoByte [
	^self ranges: (Array with: #[0 0] -> #[255 255])
]

{ #category : 'reading' }
GtPdfiCodespace class >> valueOf: aCode [
	^aCode inject: 0 into: [:sum :each | sum * 256 + each]
]

{ #category : 'accessing' }
GtPdfiCodespace >> codeLengths [
	^(ranges collect: [:each | each key size]) asSet asSortedCollection
		asArray
]

{ #category : 'splitting' }
GtPdfiCodespace >> codesOf: aByteArray [
	"PDF 32000-1 §9.7.6.2: try code lengths in increasing order, the first match wins; no match consumes one byte"
	| lengths codes position |
	lengths := self codeLengths.
	codes := OrderedCollection new.
	position := 1.
	[position <= aByteArray size] whileTrue: 
			[| length |
			length := lengths
						detect: [:each | self matches: aByteArray at: position length: each]
						ifNone: [1].
			codes add: (aByteArray copyFrom: position to: position + length - 1).
			position := position + length].
	^codes asArray
]

{ #category : 'views' }
GtPdfiCodespace >> gtRangesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Ranges';
		question: 'Which code ranges does this codespace accept, and how many bytes does each code take?';
		priority: 10;
		items: [ranges];
		column: 'Low'
			text: [:each | '<' , each key hex , '>']
			width: 100;
		column: 'High'
			text: [:each | '<' , each value hex , '>']
			width: 100;
		column: 'Bytes per code' text: [:each | each key size printString]
]

{ #category : 'splitting' }
GtPdfiCodespace >> matches: aByteArray at: aPosition length: aLength [
	aPosition + aLength - 1 > aByteArray size ifTrue: [^false].
	^ranges anySatisfy: 
			[:range |
			range key size = aLength and: 
					[(1 to: aLength) allSatisfy: 
							[:offset |
							(aByteArray at: aPosition + offset - 1) between: (range key at: offset)
								and: (range value at: offset)]]]
]

{ #category : 'printing' }
GtPdfiCodespace >> printOn: aStream [
	aStream nextPutAll: 'codespace'.
	ranges do: 
			[:each |
			aStream
				nextPutAll: ' <';
				nextPutAll: each key hex;
				nextPutAll: '>-<';
				nextPutAll: each value hex;
				nextPut: $>]
]

{ #category : 'accessing' }
GtPdfiCodespace >> ranges [
	^ranges
]

{ #category : 'initialization' }
GtPdfiCodespace >> setRanges: aCollection [
	ranges := aCollection asArray
]
