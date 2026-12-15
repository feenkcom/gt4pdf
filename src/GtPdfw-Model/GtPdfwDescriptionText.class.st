"
I write the ASCII parts of descriptions and view texts: numbers by the real rule, rectangles, colours and quoted text.
"
Class {
	#name : 'GtPdfwDescriptionText',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'text' }
GtPdfwDescriptionText class >> alphaPartOf: aColor [
	^aColor alpha < 1
		ifTrue: [' alpha ' , (self real: aColor alpha)]
		ifFalse: ['']
]

{ #category : 'text' }
GtPdfwDescriptionText class >> codePoint: anInteger [
	"U+ and 4 hexadecimal digits, or 6 outside the Basic Multilingual Plane"
	^'U+' , (GtPdfwValue hexOf: anInteger
				digits: (anInteger > 16rFFFF ifTrue: [6] ifFalse: [4]))
]

{ #category : 'text' }
GtPdfwDescriptionText class >> quoted: aString [
	"WRITER.md §W6.4: descriptions are ASCII; other characters, quote and backslash become \u and four or six hex digits"
	^String streamContents: 
			[:aStream |
			aStream nextPut: $".
			aString do: 
					[:each |
					((each asInteger between: 16r20 and: 16r7E)
						and: [('"\' includes: each) not])
							ifTrue: [aStream nextPut: each]
							ifFalse: 
								[aStream
									nextPutAll: '\u';
									nextPutAll: (GtPdfwValue hexOf: each asInteger
												digits: (each asInteger > 16rFFFF ifTrue: [6] ifFalse: [4]))]].
			aStream nextPut: $"]
]

{ #category : 'text' }
GtPdfwDescriptionText class >> real: aNumber [
	^(GtPdfwReal value: aNumber) pdfBytes asString
]

{ #category : 'text' }
GtPdfwDescriptionText class >> reals: aCollection [
	^' ' join: (aCollection collect: [:each | self real: each])
]

{ #category : 'text' }
GtPdfwDescriptionText class >> rectangle: aRectangle [
	"WRITER.md §W6.4: a rectangle is described as x y width height"
	^self reals: 
			{aRectangle origin x.
			aRectangle origin y.
			aRectangle width.
			aRectangle height}
]

{ #category : 'text' }
GtPdfwDescriptionText class >> rgbOf: aColor [
	^'rgb '
		, (self reals: 
					{aColor red.
					aColor green.
					aColor blue})
]
