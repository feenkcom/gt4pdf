"
I represent a PDF string written in literal form, (...), as read by GtPdfiObjectParser. I print myself in that form, escaping parentheses and backslashes and writing non-printable bytes as octal escapes.
"
Class {
	#name : 'GtPdfiLiteralString',
	#superclass : 'GtPdfiString',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiLiteralString >> printLiteralByte: aByte on: aStream [
	(#(40 41 92) includes: aByte)
		ifTrue: 
			[^aStream
				nextPut: $\;
				nextPut: aByte asCharacter].
	(aByte between: 32 and: 126) ifTrue: [^aStream nextPut: aByte asCharacter].
	aStream
		nextPut: $\;
		nextPutAll: (aByte printStringBase: 8 length: 3 padded: true)
]

{ #category : 'printing' }
GtPdfiLiteralString >> printPdfOn: aStream [
	aStream nextPut: $(.
	bytes do: [:each | self printLiteralByte: each on: aStream].
	aStream nextPut: $)
]
