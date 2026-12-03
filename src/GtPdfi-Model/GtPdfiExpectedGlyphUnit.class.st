"
I am an expected unit for one glyph of a shown string, with the font and the character code. I compare the text my font gives my code with the backend text of the matched actual unit, and count glyph uses per code and Unicode value.
"
Class {
	#name : 'GtPdfiExpectedGlyphUnit',
	#superclass : 'GtPdfiExpectedUnit',
	#instVars : [
		'font',
		'code'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiExpectedGlyphUnit class >> kind: aUnitKind owner: anOwner font: aFont code: aByteArray [
	^(self kind: aUnitKind owner: anOwner) setFont: aFont code: aByteArray
]

{ #category : 'glyphs' }
GtPdfiExpectedGlyphUnit >> addGlyphUseOf: aGlyph for: aFont to: aDictionary [
	| key |
	font == aFont ifFalse: [^self].
	key := self codeHex -> aGlyph unicode.
	aDictionary at: key put: (aDictionary at: key ifAbsent: [0]) + 1
]

{ #category : 'agreement' }
GtPdfiExpectedGlyphUnit >> addTextComparisonOf: anActualUnit to: aTextAgreement [
	(font textMap textOf: code)
		addAgreementWith: anActualUnit backendText
		unit: self
		to: aTextAgreement
]

{ #category : 'accessing' }
GtPdfiExpectedGlyphUnit >> code [
	^code
]

{ #category : 'accessing' }
GtPdfiExpectedGlyphUnit >> codeHex [
	^GtPdfiCodespace hexOf: code
]

{ #category : 'accessing' }
GtPdfiExpectedGlyphUnit >> copyWithKind: aUnitKind [
	^self class
		kind: aUnitKind
		owner: owner
		font: font
		code: code
]

{ #category : 'accessing' }
GtPdfiExpectedGlyphUnit >> description [
	^kind name , ' ' , self codeHex
]

{ #category : 'accessing' }
GtPdfiExpectedGlyphUnit >> font [
	^font
]

{ #category : 'initialization' }
GtPdfiExpectedGlyphUnit >> setFont: aFont code: aByteArray [
	font := aFont.
	code := aByteArray
]

{ #category : 'views' }
GtPdfiExpectedGlyphUnit >> summaryItems [
	^super summaryItems , 
			{'Font' -> font.
			'Code' -> self codeHex}
]
