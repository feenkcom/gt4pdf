"
I am a PDF name such as /Type, written from the UTF-8 bytes of my string with irregular bytes escaped as #HH.
"
Class {
	#name : 'GtPdfwName',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'string'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwName class >> named: aString [
	aString isEmpty
		ifTrue: [GtPdfwWriterError signal: 'A name cannot be empty'].
	^self new setString: aString
]

{ #category : 'private' }
GtPdfwName >> isRegularByte: anInteger [
	"WRITER.md §W4.2 rule 3: bytes outside 21-7E and the delimiters are written #HH"
	^(anInteger between: 16r21 and: 16r7E)
		and: [('#()<>[]{}/%' asByteArray includes: anInteger) not]
]

{ #category : 'initialization' }
GtPdfwName >> setString: aString [
	string := aString
]

{ #category : 'accessing' }
GtPdfwName >> string [
	^string
]

{ #category : 'writing' }
GtPdfwName >> writeOn: aByteSink [
	aByteSink nextPut: 16r2F.
	string utf8Encoded do: 
			[:each |
			(self isRegularByte: each)
				ifTrue: [aByteSink nextPut: each]
				ifFalse: 
					[aByteSink
						nextPut: 16r23;
						nextPutHex: each]]
]
