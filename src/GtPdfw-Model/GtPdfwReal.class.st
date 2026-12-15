"
I am a PDF real number. I keep the exact value rounded to ten-thousandths, so that the same number always writes the same bytes, whatever its Pharo class.
"
Class {
	#name : 'GtPdfwReal',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'number',
		'tenThousandths'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'private' }
GtPdfwReal class >> isUnambiguous: aScaledNumber nearest: anInteger [
	"WRITER.md §W4.2 rule 2: a Float product differs from the exact one by at most half a unit in the last place, so it rounds the same unless it lies that close to a half (or is too large to tell); Integers and Fractions are exact and are ambiguous only at an exact half, which the exact rule rounds the same way"
	^aScaledNumber abs < 4.0e15 and: 
			[((aScaledNumber - anInteger) abs - (1 / 2)) abs
				> (aScaledNumber abs * 1.0e-15)]
]

{ #category : 'private' }
GtPdfwReal class >> tenThousandthsOf: aNumber [
	"WRITER.md §W4.2 rule 2: ten-thousandths of the exact value, rounded half away from zero; computed directly when that gives the same result"
	| scaled nearest |
	(aNumber isNaN or: [aNumber isInfinite])
		ifTrue: 
			[GtPdfwWriterError
				signal: 'A real must be finite, not ' , aNumber printString].
	scaled := aNumber * 10000.
	nearest := scaled rounded.
	^(self isUnambiguous: scaled nearest: nearest)
		ifTrue: [nearest]
		ifFalse: [(aNumber asFraction * 10000) rounded]
]

{ #category : 'instance creation' }
GtPdfwReal class >> value: aNumber [
	^self new setNumber: aNumber
		tenThousandths: (self tenThousandthsOf: aNumber)
]

{ #category : 'private' }
GtPdfwReal >> fractionDigitsOf: anInteger [
	| digits |
	digits := anInteger printPaddedWith: $0 to: 4.
	^digits first: (digits findLast: [:each | each ~= $0])
]

{ #category : 'accessing' }
GtPdfwReal >> number [
	^number
]

{ #category : 'initialization' }
GtPdfwReal >> setNumber: aNumber tenThousandths: anInteger [
	number := aNumber.
	tenThousandths := anInteger
]

{ #category : 'accessing' }
GtPdfwReal >> tenThousandths [
	^tenThousandths
]

{ #category : 'writing' }
GtPdfwReal >> writeOn: aByteSink [
	| magnitude remainder |
	tenThousandths = 0 ifTrue: [^aByteSink nextPutAscii: '0'].
	tenThousandths < 0 ifTrue: [aByteSink nextPutAscii: '-'].
	magnitude := tenThousandths abs.
	aByteSink nextPutAscii: (magnitude // 10000) printString.
	remainder := magnitude \\ 10000.
	remainder = 0
		ifFalse: [aByteSink nextPutAscii: '.' , (self fractionDigitsOf: remainder)]
]
