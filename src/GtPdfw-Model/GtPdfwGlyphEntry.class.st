"
I am one entry of a glyph run: a glyph, the text it stands for, its advance in font units and an adjustment.
"
Class {
	#name : 'GtPdfwGlyphEntry',
	#superclass : 'Object',
	#instVars : [
		'glyph',
		'text',
		'advance',
		'adjustment'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphEntry class >> glyph: aGlyph text: aString advance: anAdvance adjustment: anAdjustment [
	^self new
		setGlyph: aGlyph
		text: aString
		advance: anAdvance
		adjustment: anAdjustment
]

{ #category : 'accessing' }
GtPdfwGlyphEntry >> adjustment [
	^adjustment
]

{ #category : 'accessing' }
GtPdfwGlyphEntry >> advance [
	^advance
]

{ #category : 'printing' }
GtPdfwGlyphEntry >> codePointsDescription [
	^' '
		join: (text asArray collect: 
					[:each |
					'U+' , (GtPdfwValue hexOf: each asInteger
								digits: (each asInteger > 16rFFFF ifTrue: [6] ifFalse: [4]))])
]

{ #category : 'accessing' }
GtPdfwGlyphEntry >> glyph [
	^glyph
]

{ #category : 'testing' }
GtPdfwGlyphEntry >> hasAdjustment [
	^adjustment ~= 0
]

{ #category : 'printing' }
GtPdfwGlyphEntry >> printOn: aStream [
	aStream
		nextPutAll: 'glyph ';
		print: glyph;
		nextPutAll: ' for ';
		nextPutAll: (GtPdfwDescriptionText quoted: text)
]

{ #category : 'initialization' }
GtPdfwGlyphEntry >> setGlyph: aGlyph text: aString advance: anAdvance adjustment: anAdjustment [
	glyph := aGlyph.
	text := aString.
	advance := anAdvance.
	adjustment := anAdjustment
]

{ #category : 'accessing' }
GtPdfwGlyphEntry >> text [
	^text
]
