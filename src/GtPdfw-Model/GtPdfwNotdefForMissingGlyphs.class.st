"
I show a character without a glyph with glyph 0 (.notdef) and the advance of glyph 0, with its own text (new, the default of every face) or none (withoutText: no ToUnicode entry), and record it as a missing glyph (WRITER.md §W7.3).
"
Class {
	#name : 'GtPdfwNotdefForMissingGlyphs',
	#superclass : 'GtPdfwMissingGlyphPolicy',
	#instVars : [
		'keepsText'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwNotdefForMissingGlyphs class >> withoutText [
	"The character is shown as .notdef and left out of the text (no ToUnicode entry)"
	^self new setKeepsText: false
]

{ #category : 'glyph runs' }
GtPdfwNotdefForMissingGlyphs >> advanceIn: aFace [
	^aFace advanceOf: 0
]

{ #category : 'glyph runs' }
GtPdfwNotdefForMissingGlyphs >> entryFor: aCharacter of: aFace missing: aCollection [
	"WRITER.md §W7.3: glyph 0 with the character's own text (or none) and the glyph's advance, recorded as missing"
	aCollection add: aCharacter.
	^GtPdfwGlyphEntry
		glyph: 0
		text: (keepsText ifTrue: [String with: aCharacter] ifFalse: [''])
		advance: (self advanceIn: aFace)
		adjustment: 0
]

{ #category : 'initialization' }
GtPdfwNotdefForMissingGlyphs >> initialize [
	super initialize.
	keepsText := true
]

{ #category : 'printing' }
GtPdfwNotdefForMissingGlyphs >> printOn: aStream [
	aStream nextPutAll: (keepsText
				ifTrue: ['.notdef, text kept']
				ifFalse: ['.notdef, no text'])
]

{ #category : 'private' }
GtPdfwNotdefForMissingGlyphs >> setKeepsText: aBoolean [
	keepsText := aBoolean
]
