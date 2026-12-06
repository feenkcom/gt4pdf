"
I am a PDF literal string (between parentheses) holding bytes. My class side makes text strings, destination names and URIs by their encoding rules.
"
Class {
	#name : 'GtPdfwLiteralString',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'bytes'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLiteralString class >> bytes: aByteArray [
	^self new setBytes: aByteArray asByteArray copy
]

{ #category : 'instance creation' }
GtPdfwLiteralString class >> destinationName: aString [
	^self bytes: aString utf8Encoded
]

{ #category : 'converting' }
GtPdfwLiteralString class >> percentEncoded: aString [
	"WRITER.md §W4.2 rule 4: characters outside 21-7E become %HH of their UTF-8 bytes"
	^String streamContents: 
			[:aStream |
			aString do: 
					[:each |
					(each asInteger between: 16r21 and: 16r7E)
						ifTrue: [aStream nextPut: each]
						ifFalse: 
							[(String with: each) utf8Encoded do: 
									[:byte |
									aStream
										nextPut: $%;
										nextPutAll: (GtPdfwValue hexOf: byte digits: 2)]]]]
]

{ #category : 'converting' }
GtPdfwLiteralString class >> put16: anInteger on: aStream [
	aStream
		nextPut: (anInteger bitShift: -8);
		nextPut: (anInteger bitAnd: 16rFF)
]

{ #category : 'instance creation' }
GtPdfwLiteralString class >> textString: aString [
	"WRITER.md §W4.2 rule 6"
	^(aString allSatisfy: [:each | each asInteger between: 16r20 and: 16r7E])
		ifTrue: [self bytes: aString asByteArray]
		ifFalse: [self bytes: #[16rFE 16rFF] , (self utf16BigEndianOf: aString)]
]

{ #category : 'instance creation' }
GtPdfwLiteralString class >> uri: aString [
	^self bytes: (self percentEncoded: aString) asByteArray
]

{ #category : 'converting' }
GtPdfwLiteralString class >> utf16BigEndianOf: aString [
	^ByteArray streamContents: 
			[:aStream |
			aString do: 
					[:each |
					each asInteger > 16rFFFF
						ifTrue: 
							[| offset |
							offset := each asInteger - 16r10000.
							self put16: 16rD800 + (offset bitShift: -10) on: aStream.
							self put16: 16rDC00 + (offset bitAnd: 16r3FF) on: aStream]
						ifFalse: [self put16: each asInteger on: aStream]]]
]

{ #category : 'accessing' }
GtPdfwLiteralString >> bytes [
	^bytes copy
]

{ #category : 'initialization' }
GtPdfwLiteralString >> setBytes: aByteArray [
	bytes := aByteArray
]

{ #category : 'private' }
GtPdfwLiteralString >> writeByte: anInteger on: aByteSink [
	"WRITER.md §W4.2 rule 4"
	('\()' asByteArray includes: anInteger)
		ifTrue: 
			[^aByteSink
				nextPut: 16r5C;
				nextPut: anInteger].
	(anInteger between: 16r20 and: 16r7E)
		ifTrue: [^aByteSink nextPut: anInteger].
	aByteSink
		nextPut: 16r5C;
		nextPut: $0 asInteger + (anInteger // 64);
		nextPut: $0 asInteger + (anInteger // 8 \\ 8);
		nextPut: $0 asInteger + (anInteger \\ 8)
]

{ #category : 'writing' }
GtPdfwLiteralString >> writeOn: aByteSink [
	aByteSink nextPut: 16r28.
	bytes do: [:each | self writeByte: each on: aByteSink].
	aByteSink nextPut: 16r29
]
