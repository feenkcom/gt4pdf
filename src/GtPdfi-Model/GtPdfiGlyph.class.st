"
I am a glyph as the rendering backend reported it in a page dump: glyph id, Unicode value, font name, origin, size, text rendering matrix and advance. My box spans the advance and -0.2 to 0.8 in glyph space, mapped by that matrix; once adopted by a source rendering I answer the units and owners I belong to.
"
Class {
	#name : 'GtPdfiGlyph',
	#superclass : 'Object',
	#instVars : [
		'gid',
		'unicode',
		'font',
		'origin',
		'size',
		'trm',
		'advance',
		'sourceRendering'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiGlyph class >> gid: aGid unicode: aUnicode font: aFontName origin: aPoint size: aSize trm: aMatrix advance: anAdvance [
	^self new
		setGid: aGid
		unicode: aUnicode
		font: aFontName
		origin: aPoint
		size: aSize
		trm: aMatrix
		advance: anAdvance
]

{ #category : 'accessing' }
GtPdfiGlyph class >> unknownCharacter [
	"U+FFFD, the Unicode replacement character"
	^Character value: 16rFFFD
]

{ #category : 'attribution' }
GtPdfiGlyph >> addActualUnitOf: aTextEvent kind: aUnitKind to: aCollection [
	aCollection add: (GtPdfiActualUnit
				kind: aUnitKind
				event: aTextEvent
				glyph: self
				area: self area)
]

{ #category : 'glyphs' }
GtPdfiGlyph >> addGlyphUseOf: anExpectedUnit for: aFont to: aDictionary [
	anExpectedUnit addGlyphUseOf: self for: aFont to: aDictionary
]

{ #category : 'attribution' }
GtPdfiGlyph >> adoptRendering: aSourceRendering [
	sourceRendering := aSourceRendering
]

{ #category : 'accessing' }
GtPdfiGlyph >> advance [
	^advance
]

{ #category : 'printing' }
GtPdfiGlyph >> advanceDescription [
	^advance printString
]

{ #category : 'areas' }
GtPdfiGlyph >> area [
	^self bbox asArea
]

{ #category : 'accessing' }
GtPdfiGlyph >> bbox [
	"§7.7: the glyph box x in [0, advance], y in [-0.2, 0.8] in glyph space"
	^(GtPdfiRect
		left: 0
		top: -0.2
		right: advance
		bottom: 0.8) transformedBy: trm
]

{ #category : 'accessing' }
GtPdfiGlyph >> character [
	^self characterOr: $?
]

{ #category : 'accessing' }
GtPdfiGlyph >> characterOr: aCharacter [
	^unicode >= 0 ifTrue: [Character value: unicode] ifFalse: [aCharacter]
]

{ #category : 'accessing' }
GtPdfiGlyph >> font [
	^font
]

{ #category : 'accessing' }
GtPdfiGlyph >> gid [
	^gid
]

{ #category : 'printing' }
GtPdfiGlyph >> gidDescription [
	^gid printString
]

{ #category : 'views' }
GtPdfiGlyph >> gtGeometryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Character' -> self character asString.
			'Unicode' -> unicode.
			'Gid' -> gid.
			'Font' -> font.
			'Origin' -> origin.
			'Size' -> size.
			'Trm' -> trm.
			'Advance' -> advance.
			'Area' -> self bbox}]
		on: aView
		title: 'Geometry'
		priority: 10)
		question: 'Which character, font, position, size and area does this glyph have?';
		yourself
]

{ #category : 'views' }
GtPdfiGlyph >> gtOwnerFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		owners: [self owners]
		on: aView
		title: 'Owner'
		priority: 25)
		question: 'Which operations of the content stream own this glyph?';
		yourself
]

{ #category : 'views' }
GtPdfiGlyph >> gtRenderedFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Rendered';
		question: 'Where is this glyph on the rendered page?';
		priority: 20;
		stencil: 
				[sourceRendering rendering
					highlightElementOf: (sourceRendering unitsOfGlyph: self)]
]

{ #category : 'initialization' }
GtPdfiGlyph >> initialize [
	super initialize.
	sourceRendering := GtPdfiNoSourceRendering new
]

{ #category : 'testing' }
GtPdfiGlyph >> isCharacterContinuation [
	^false
]

{ #category : 'testing' }
GtPdfiGlyph >> isPresent [
	^true
]

{ #category : 'accessing' }
GtPdfiGlyph >> origin [
	^origin
]

{ #category : 'printing' }
GtPdfiGlyph >> originXDescription [
	^GtPdfiValue keyOfNumber: origin x
]

{ #category : 'printing' }
GtPdfiGlyph >> originYDescription [
	^GtPdfiValue keyOfNumber: origin y
]

{ #category : 'attribution' }
GtPdfiGlyph >> owners [
	^sourceRendering ownersOfUnits: (sourceRendering unitsOfGlyph: self)
]

{ #category : 'printing' }
GtPdfiGlyph >> printDetailOn: aStream [
	aStream
		nextPut: self character;
		space
]

{ #category : 'printing' }
GtPdfiGlyph >> printOn: aStream [
	aStream
		nextPutAll: 'glyph ';
		nextPut: self character;
		nextPutAll: ' (gid ';
		print: gid;
		nextPutAll: ') at ';
		print: origin
]

{ #category : 'initialization' }
GtPdfiGlyph >> setGid: aGid unicode: aUnicode font: aFontName origin: aPoint size: aSize trm: aMatrix advance: anAdvance [
	gid := aGid.
	unicode := aUnicode.
	font := aFontName.
	origin := aPoint.
	size := aSize.
	trm := aMatrix.
	advance := anAdvance
]

{ #category : 'accessing' }
GtPdfiGlyph >> size [
	^size
]

{ #category : 'attribution' }
GtPdfiGlyph >> sourceRendering [
	^sourceRendering
]

{ #category : 'accessing' }
GtPdfiGlyph >> textOrigin [
	^'glyph'
]

{ #category : 'accessing' }
GtPdfiGlyph >> trm [
	^trm
]

{ #category : 'accessing' }
GtPdfiGlyph >> unicode [
	^unicode
]

{ #category : 'printing' }
GtPdfiGlyph >> unicodeDescription [
	^unicode >= 0
		ifTrue: ['U+' , (unicode printPaddedWith: $0 to: 4 base: 16)]
		ifFalse: ['unknown']
]
