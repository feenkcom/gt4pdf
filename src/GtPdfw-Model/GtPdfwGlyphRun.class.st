"
I am a run of glyphs of one face at one size: one entry per character (glyph, text, advance, adjustment) and the characters the face could not show. Text commands carry me.
"
Class {
	#name : 'GtPdfwGlyphRun',
	#superclass : 'Object',
	#instVars : [
		'face',
		'size',
		'entries',
		'missingCharacters'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGlyphRun class >> face: aFace size: aNumber entries: anArray missingCharacters: aCollection [
	^self new
		setFace: aFace
		size: aNumber
		entries: anArray
		missingCharacters: aCollection
]

{ #category : 'instance creation' }
GtPdfwGlyphRun class >> glyphs: anArray face: aFace size: aNumber [
	"WRITER.md §W7.3: each glyph gets the text the face's cmap gives it"
	^self
		face: aFace
		size: aNumber
		entries: (anArray collect: 
					[:each |
					GtPdfwGlyphEntry
						glyph: each
						text: (aFace textOfGlyph: each)
						advance: (aFace advanceOf: each)
						adjustment: 0])
		missingCharacters: #()
]

{ #category : 'metrics' }
GtPdfwGlyphRun >> ascent [
	^face ascender * size / 1000
]

{ #category : 'metrics' }
GtPdfwGlyphRun >> boundsAt: aBaselinePoint [
	^aBaselinePoint x @ (aBaselinePoint y + self descent)
		corner: (aBaselinePoint x + self width) @ (aBaselinePoint y + self ascent)
]

{ #category : 'metrics' }
GtPdfwGlyphRun >> descent [
	^face descender * size / 1000
]

{ #category : 'accessing' }
GtPdfwGlyphRun >> entries [
	^entries
]

{ #category : 'accessing' }
GtPdfwGlyphRun >> face [
	^face
]

{ #category : 'accessing' }
GtPdfwGlyphRun >> fontSize [
	^size
]

{ #category : 'accessing' }
GtPdfwGlyphRun >> glyphs [
	^entries collect: [:each | each glyph]
]

{ #category : 'views' }
GtPdfwGlyphRun >> gtDrawingFor: aView [
	<gtView>
	^(aView forward)
		title: 'Drawing';
		question: 'What does this glyph run look like, drawn from its glyph outlines?';
		priority: 20;
		object: [self preview];
		view: #gtPreviewFor:
]

{ #category : 'views' }
GtPdfwGlyphRun >> gtGlyphsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Glyphs';
		question: 'Which glyph, with which advance, shows each character of this run?';
		priority: 10;
		items: [entries];
		column: 'Character'
			text: [:each | each text]
			width: 70;
		column: 'Code point'
			text: [:each | each codePointsDescription]
			width: 100;
		column: 'Glyph'
			text: [:each | each glyph]
			width: 70;
		column: 'Advance' text: [:each | each advance]
]

{ #category : 'testing' }
GtPdfwGlyphRun >> hasAdjustments [
	^entries anySatisfy: [:each | each hasAdjustment]
]

{ #category : 'testing' }
GtPdfwGlyphRun >> isEmpty [
	^entries isEmpty
]

{ #category : 'accessing' }
GtPdfwGlyphRun >> missingCharacters [
	^missingCharacters
]

{ #category : 'metrics' }
GtPdfwGlyphRun >> pointsOf: aNumberOfFontUnits [
	"WRITER.md §W7.3: font units in whole thousandths of an em (§W7.2), at the run's size"
	^(face thousandthsOf: aNumberOfFontUnits) * size / 1000
]

{ #category : 'previewing' }
GtPdfwGlyphRun >> preview [
	"The run in black on a page of its width and line height and a margin of 10"
	^GtPdfwPagePreview pageSize: (GtPdfwPageSize width: self width + 20
				height: self ascent - self descent + 20)
		commands: 
			{GtPdfwTextCommand
				glyphRun: self
				at: 10 @ (10 - self descent)
				color: Color black}
]

{ #category : 'printing' }
GtPdfwGlyphRun >> printOn: aStream [
	aStream
		nextPutAll: 'glyph run ';
		nextPutAll: (GtPdfwDescriptionText quoted: self string);
		space;
		nextPutAll: face postScriptName;
		space;
		nextPutAll: (GtPdfwDescriptionText real: size)
]

{ #category : 'initialization' }
GtPdfwGlyphRun >> setFace: aFace size: aNumber entries: anArray missingCharacters: aCollection [
	face := aFace.
	size := aNumber.
	entries := anArray asArray.
	missingCharacters := aCollection asArray
]

{ #category : 'accessing' }
GtPdfwGlyphRun >> string [
	^String
		streamContents: [:aStream | entries do: [:each | aStream nextPutAll: each text]]
]

{ #category : 'accessing' }
GtPdfwGlyphRun >> texts [
	^entries collect: [:each | each text]
]

{ #category : 'metrics' }
GtPdfwGlyphRun >> width [
	"WRITER.md §W7.3: the advances less the adjustments, as the TJ operator draws them"
	^entries inject: 0
		into: [:sum :each | sum + (self pointsOf: each advance) - (each adjustment * size / 1000)]
]
