"
I am one code shown by a text-showing operation, with its index, the font, the glyph the backend rendered for it and the text the font's text map gives the code. My text is that font text, else the character of the glyph, else U+FFFD, and I know where it starts in the text of the operation.
"
Class {
	#name : 'GtPdfiShownCharacter',
	#superclass : 'Object',
	#instVars : [
		'index',
		'code',
		'font',
		'glyph',
		'codeText',
		'textStart'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiShownCharacter class >> index: anInteger code: aByteArray font: aFont glyph: aGlyph textStart: aPosition [
	^self new
		setIndex: anInteger
		code: aByteArray
		font: aFont
		glyph: aGlyph
		textStart: aPosition
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> code [
	^code
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> codeHex [
	^GtPdfiCodespace hexOf: code
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> codeText [
	^codeText
]

{ #category : 'printing' }
GtPdfiShownCharacter >> description [
	^self codeHex , ' ' , self text , ' ' , self unicodeDescription
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> font [
	^font
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> glyph [
	^glyph
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> glyphText [
	^String with: (glyph characterOr: GtPdfiGlyph unknownCharacter)
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> glyphTextOrigin [
	^glyph textOrigin
]

{ #category : 'views' }
GtPdfiShownCharacter >> gtGlyphFor: aView [
	<gtView>
	^(aView forward)
		title: 'Glyph';
		question: 'Which glyph did the backend draw for this character, and where?';
		priority: 20;
		object: [glyph];
		view: #gtGeometryFor:
]

{ #category : 'views' }
GtPdfiShownCharacter >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Index' -> index.
			'Code' -> self codeHex.
			'Text' -> self text.
			'Unicode' -> self unicodeDescription.
			'Text origin' -> self textOrigin.
			'Font' -> font.
			'Glyph' -> glyph}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which code, text and glyph make up this shown character, and where does its text come from?';
		yourself
]

{ #category : 'testing' }
GtPdfiShownCharacter >> hasFontText [
	^codeText isPresent
]

{ #category : 'views' }
GtPdfiShownCharacter >> highlightIn: aText offset: anInteger [
	(aText from: anInteger + textStart
		to: anInteger + textStart + self text size - 1)
			highlight: BrGlamorousColors textHighlightColor
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> index [
	^index
]

{ #category : 'printing' }
GtPdfiShownCharacter >> indexDescription [
	^index printString
]

{ #category : 'printing' }
GtPdfiShownCharacter >> printOn: aStream [
	aStream
		nextPutAll: 'character ';
		print: index;
		space;
		nextPutAll: self codeHex;
		space;
		nextPutAll: self text
]

{ #category : 'initialization' }
GtPdfiShownCharacter >> setIndex: anInteger code: aByteArray font: aFont glyph: aGlyph textStart: aPosition [
	index := anInteger.
	code := aByteArray.
	font := aFont.
	glyph := aGlyph.
	codeText := aFont textMap textOf: aByteArray.
	textStart := aPosition
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> text [
	"INSTRUCTIONS §14.4: the text the font gives the code, else the character of the glyph, else U+FFFD"
	^codeText textFor: self
]

{ #category : 'accessing' }
GtPdfiShownCharacter >> textOrigin [
	^codeText originFor: self
]

{ #category : 'printing' }
GtPdfiShownCharacter >> unicodeDescription [
	^GtPdfiTextEncodings unicodeDescriptionOf: self text
]
