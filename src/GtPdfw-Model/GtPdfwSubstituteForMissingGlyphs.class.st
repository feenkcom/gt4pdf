"
I show a character the face cannot map with the glyph of a substitute character. I am configured with the substitute, whether the layout advance is zero or the substitute glyph's, whether the text is the original character or the substitute, and whether a missing glyph is recorded.
"
Class {
	#name : 'GtPdfwSubstituteForMissingGlyphs',
	#superclass : 'GtPdfwMissingGlyphPolicy',
	#instVars : [
		'character',
		'hasZeroAdvance',
		'keepsOriginalText',
		'recordsProblem'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwSubstituteForMissingGlyphs class >> character: aCharacter zeroAdvance: aBoolean originalText: anotherBoolean recordsProblem: aThirdBoolean [
	^self new
		setCharacter: aCharacter
		zeroAdvance: aBoolean
		originalText: anotherBoolean
		recordsProblem: aThirdBoolean
]

{ #category : 'glyph runs' }
GtPdfwSubstituteForMissingGlyphs >> advanceIn: aFace [
	"A zero advance changes only the layout: the PDF shows the substitute's code, whose /W is the substitute glyph's width"
	(self isShownIn: aFace)
		ifFalse: [^GtPdfwNotdefForMissingGlyphs new advanceIn: aFace].
	^hasZeroAdvance
		ifTrue: [0]
		ifFalse: [aFace advanceOf: (aFace glyphOf: character)]
]

{ #category : 'glyph runs' }
GtPdfwSubstituteForMissingGlyphs >> entryFor: aCharacter of: aFace missing: aCollection [
	"A substitute the face cannot show is no substitute: the character is shown as .notdef and recorded as missing"
	(self isShownIn: aFace)
		ifFalse: 
			[^GtPdfwNotdefForMissingGlyphs new
				entryFor: aCharacter
				of: aFace
				missing: aCollection].
	recordsProblem ifTrue: [aCollection add: aCharacter].
	^GtPdfwGlyphEntry
		glyph: (aFace glyphOf: character)
		text: (String
				with: (keepsOriginalText ifTrue: [aCharacter] ifFalse: [character]))
		advance: (self advanceIn: aFace)
		adjustment: 0
]

{ #category : 'testing' }
GtPdfwSubstituteForMissingGlyphs >> isShownIn: aFace [
	^(aFace glyphOf: character) ~= 0
]

{ #category : 'printing' }
GtPdfwSubstituteForMissingGlyphs >> printOn: aStream [
	aStream
		nextPutAll: 'substitute U+';
		nextPutAll: (character asInteger printPaddedWith: $0 to: 4 base: 16).
	hasZeroAdvance ifTrue: [aStream nextPutAll: ', zero advance'].
	keepsOriginalText ifTrue: [aStream nextPutAll: ', original text'].
	recordsProblem ifTrue: [aStream nextPutAll: ', problem recorded']
]

{ #category : 'initialization' }
GtPdfwSubstituteForMissingGlyphs >> setCharacter: aCharacter zeroAdvance: aBoolean originalText: anotherBoolean recordsProblem: aThirdBoolean [
	character := aCharacter.
	hasZeroAdvance := aBoolean.
	keepsOriginalText := anotherBoolean.
	recordsProblem := aThirdBoolean
]
