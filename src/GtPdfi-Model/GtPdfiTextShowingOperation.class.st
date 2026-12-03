"
I am an operation of a text showing operator: Tj, TJ, the single-quote or the double-quote operator. I split my shown strings into codes with the font of my state before, pair them with the rendered glyphs as GtPdfiShownCharacter instances, answer the resulting text, and produce a GtPdfiChangedTextShowingOperation in a diff.
"
Class {
	#name : 'GtPdfiTextShowingOperation',
	#superclass : 'GtPdfiDrawingOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiTextShowingOperation >> categoryNoun [
	^'text'
]

{ #category : 'diff' }
GtPdfiTextShowingOperation >> changeTo: anOperation [
	^GtPdfiChangedTextShowingOperation from: self to: anOperation
]

{ #category : 'text' }
GtPdfiTextShowingOperation >> codes [
	"INSTRUCTIONS §14.4: split as the attribution walk does, with the font of the state before"
	| font |
	font := self stateBefore font.
	^self shownStrings
		flatCollect: [:each | font codespace codesOf: each bytes]
]

{ #category : 'text' }
GtPdfiTextShowingOperation >> codesHex [
	^' ' join: (self codes collect: [:each | GtPdfiCodespace hexOf: each])
]

{ #category : 'accessing' }
GtPdfiTextShowingOperation >> displayedText [
	^self text
]

{ #category : 'effects' }
GtPdfiTextShowingOperation >> fieldsUsed [
	^
	{GtPdfiCtmField new.
	GtPdfiLineMatrixField new.
	GtPdfiFontField new.
	GtPdfiFontSizeField new.
	GtPdfiCharacterSpacingField new.
	GtPdfiWordSpacingField new.
	GtPdfiHorizontalScalingField new.
	GtPdfiLeadingField new.
	GtPdfiRiseField new.
	GtPdfiRenderModeField new.
	GtPdfiRenderingIntentField new}
			, GtPdfiStateField fillFields , GtPdfiStateField strokeFields
]

{ #category : 'views' }
GtPdfiTextShowingOperation >> gtCharactersFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Characters';
		question: 'Which character codes, Unicode text and glyphs does this operation show?';
		priority: 2;
		items: [self shownCharacters];
		column: 'Index'
			text: [:each | each index printString]
			width: 50;
		column: 'Code'
			text: [:each | each codeHex]
			width: 80;
		column: 'Text'
			text: [:each | GtPdfiViewSupport oneLine: each text]
			width: 60;
		column: 'Unicode'
			text: [:each | each unicodeDescription]
			width: 120;
		column: 'Text origin'
			text: [:each | each textOrigin]
			width: 120;
		column: 'Glyph id'
			text: [:each | each glyph gidDescription]
			width: 70;
		column: 'Advance'
			text: [:each | each glyph advanceDescription]
			width: 80;
		column: 'Origin x'
			text: [:each | each glyph originXDescription]
			width: 80;
		column: 'Origin y' text: [:each | each glyph originYDescription]
]

{ #category : 'views' }
GtPdfiTextShowingOperation >> gtTextFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: self textDescription
		on: aView
		title: 'Text'
		priority: 1)
		question: 'What text does this operation show, and in which font and size?';
		yourself
]

{ #category : 'testing' }
GtPdfiTextShowingOperation >> hasFontText [
	^self shownCharacters contains: [:each | each hasFontText]
]

{ #category : 'accessing' }
GtPdfiTextShowingOperation >> shownCharacters [
	| glyphs font start |
	glyphs := self rendering glyphsOf: self.
	font := self stateBefore font.
	start := 1.
	^self codes withIndexCollect: 
			[:code :position |
			| character |
			character := GtPdfiShownCharacter
						index: position
						code: code
						font: font
						glyph: (glyphs at: position ifAbsent: [GtPdfiNoGlyph new])
						textStart: start.
			start := start + character text size.
			character]
]

{ #category : 'accessing' }
GtPdfiTextShowingOperation >> shownText [
	"INSTRUCTIONS §14.4: without any text from the font, a page without rendering cannot tell the characters"
	^self hasFontText
		ifTrue: [GtPdfiViewSupport oneLine: self text]
		ifFalse: [self rendering shownTextOf: self]
]

{ #category : 'accessing' }
GtPdfiTextShowingOperation >> text [
	^String streamContents: 
			[:stream |
			self shownCharacters do: [:each | stream nextPutAll: each text]]
]

{ #category : 'accessing' }
GtPdfiTextShowingOperation >> textDescription [
	| state |
	state := self stateBefore.
	^self shownText , String cr , 'font /' , state fontName , ' '
		, (GtPdfiValue keyOfNumber: state fontSize) , ', '
		, self codes size printString , ' codes'
]
