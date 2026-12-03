"
I represent a text call recorded by the backend (fill, stroke, clip, clip stroke or invisible) with its glyphs, colour space, colour and alpha. I give one actual unit per glyph, character continuations excepted, with the unit kind of my mode, and my area is the union of the glyph areas.
"
Class {
	#name : 'GtPdfiTextEvent',
	#superclass : 'GtPdfiEvent',
	#instVars : [
		'mode',
		'glyphs',
		'colorSpace',
		'color',
		'alpha'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiTextEvent class >> mode: aTextMode glyphs: aCollection colorSpace: aColorSpace color: aColor alpha: anAlpha [
	^self new
		setMode: aTextMode
		glyphs: aCollection
		colorSpace: aColorSpace
		color: aColor
		alpha: anAlpha
]

{ #category : 'attribution' }
GtPdfiTextEvent >> addActualUnitsTo: aCollection within: aPageBounds [
	glyphs do: 
			[:each |
			each
				addActualUnitOf: self
				kind: mode unitKind
				to: aCollection]
]

{ #category : 'attribution' }
GtPdfiTextEvent >> adoptRendering: aSourceRendering [
	super adoptRendering: aSourceRendering.
	glyphs do: [:each | each adoptRendering: aSourceRendering]
]

{ #category : 'accessing' }
GtPdfiTextEvent >> alpha [
	^alpha
]

{ #category : 'areas' }
GtPdfiTextEvent >> areaWithin: aPageBounds [
	^glyphs inject: GtPdfiNoArea new
		into: [:area :each | area union: each area]
]

{ #category : 'accessing' }
GtPdfiTextEvent >> color [
	^color
]

{ #category : 'accessing' }
GtPdfiTextEvent >> colorSpace [
	^colorSpace
]

{ #category : 'accessing' }
GtPdfiTextEvent >> details [
	^glyphs size printString , ' glyphs: ' , (self text truncateTo: 60)
]

{ #category : 'views' }
GtPdfiTextEvent >> drawOn: aContainer bounds: aRect [
	glyphs
		do: [:each | aContainer addChild: (each bbox outlineElementColor: Color blue)]
]

{ #category : 'accessing' }
GtPdfiTextEvent >> factKey [
	^'text:' , mode name
]

{ #category : 'views' }
GtPdfiTextEvent >> geometryItems [
	^super geometryItems , 
			{'Mode' -> mode.
			'Text' -> self text.
			'Glyphs' -> glyphs size.
			'Colour space' -> colorSpace.
			'Colour' -> color.
			'Alpha' -> alpha}
]

{ #category : 'accessing' }
GtPdfiTextEvent >> glyphs [
	^glyphs
]

{ #category : 'views' }
GtPdfiTextEvent >> gtGlyphsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Glyphs';
		question: 'Which glyphs does this text event show, with their characters, fonts, origins and sizes?';
		priority: 20;
		items: [glyphs];
		column: 'Char'
			text: [:each | each character asString]
			width: 40;
		column: 'Unicode'
			text: [:each | each unicode printString]
			width: 60;
		column: 'Gid'
			text: [:each | each gid printString]
			width: 50;
		column: 'Font'
			text: [:each | each font]
			width: 140;
		column: 'Origin'
			text: [:each | each origin printString]
			width: 140;
		column: 'Size'
			text: [:each | each size printString]
			width: 50;
		column: 'Area' text: [:each | each bbox printString]
]

{ #category : 'accessing' }
GtPdfiTextEvent >> kindName [
	^'text'
]

{ #category : 'accessing' }
GtPdfiTextEvent >> mode [
	^mode
]

{ #category : 'printing' }
GtPdfiTextEvent >> printOn: aStream [
	aStream
		nextPutAll: self factKey;
		space;
		print: glyphs size;
		nextPutAll: ' glyphs'
]

{ #category : 'initialization' }
GtPdfiTextEvent >> setMode: aTextMode glyphs: aCollection colorSpace: aColorSpace color: aColor alpha: anAlpha [
	mode := aTextMode.
	glyphs := aCollection asArray.
	colorSpace := aColorSpace.
	color := aColor.
	alpha := anAlpha
]

{ #category : 'accessing' }
GtPdfiTextEvent >> text [
	^String
		streamContents: [:stream | glyphs do: [:each | stream nextPut: each character]]
]

{ #category : 'accessing' }
GtPdfiTextEvent >> textOfGlyph: aGlyph [
	"INSTRUCTIONS §7.8: the glyph's character, then those of its character continuations"
	| first last |
	first := glyphs identityIndexOf: aGlyph.
	last := first.
	[last < glyphs size and: [(glyphs at: last + 1) isCharacterContinuation]]
		whileTrue: [last := last + 1].
	^String streamContents: 
			[:stream |
			first to: last
				do: 
					[:index |
					stream
						nextPut: ((glyphs at: index) characterOr: GtPdfiGlyph unknownCharacter)]]
]

{ #category : 'attribution' }
GtPdfiTextEvent >> unitKind [
	^mode unitKind
]
