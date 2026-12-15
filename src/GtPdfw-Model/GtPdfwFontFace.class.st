"
I am a font face: a TrueType file with its family, weight and style, giving metrics in thousandths of an em, glyphs for characters, outlines and glyph runs.
"
Class {
	#name : 'GtPdfwFontFace',
	#superclass : 'Object',
	#instVars : [
		'file',
		'familyName',
		'weight',
		'isItalic',
		'missingGlyphPolicy',
		'widthRule',
		'coverage'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFontFace class >> file: aTrueTypeFile [
	^self
		file: aTrueTypeFile
		familyName: aTrueTypeFile familyName
		weight: aTrueTypeFile weightClass
		italic: aTrueTypeFile italicAngle ~= 0
]

{ #category : 'instance creation' }
GtPdfwFontFace class >> file: aTrueTypeFile familyName: aString weight: aNumber italic: aBoolean [
	^self new
		setFile: aTrueTypeFile
		familyName: aString
		weight: aNumber
		italic: aBoolean
]

{ #category : 'instance creation' }
GtPdfwFontFace class >> fromFile: aFileReference [
	^self file: (GtPdfwTrueTypeFile
				bytes: (aFileReference binaryReadStreamDo: [:aStream | aStream upToEnd]))
]

{ #category : 'ston persistence' }
GtPdfwFontFace class >> fromSton: aSTONReader [
	| values |
	values := Dictionary new.
	aSTONReader parseMapDo: [:key :value | values at: key put: value].
	^GtPdfwFonts
		face: (values at: #family)
		weight: (values at: #weight)
		italic: (values at: #italic)
]

{ #category : 'glyphs' }
GtPdfwFontFace >> advanceOf: aGlyph [
	^file advanceOf: aGlyph
]

{ #category : 'metrics' }
GtPdfwFontFace >> ascender [
	^self thousandthsOf: file ascender
]

{ #category : 'metrics' }
GtPdfwFontFace >> boundingBox [
	^file boundingBox collect: [:each | self thousandthsOf: each]
]

{ #category : 'metrics' }
GtPdfwFontFace >> capHeight [
	^self thousandthsOf: file capHeight
]

{ #category : 'glyphs' }
GtPdfwFontFace >> componentsOf: aGlyph [
	^file componentsOf: aGlyph
]

{ #category : 'metrics' }
GtPdfwFontFace >> descender [
	^self thousandthsOf: file descender
]

{ #category : 'glyph runs' }
GtPdfwFontFace >> entryFor: aCharacter missing: aCollection [
	"WRITER.md §W7.3: the missing-glyph policy gives the entry of a character the cmap does not map"
	| glyph |
	glyph := self glyphOf: aCharacter.
	^glyph = 0
		ifTrue: 
			[missingGlyphPolicy entryFor: aCharacter of: self missing: aCollection]
		ifFalse: 
			[GtPdfwGlyphEntry
				glyph: glyph
				text: (String with: aCharacter)
				advance: (self advanceOf: glyph)
				adjustment: 0]
]

{ #category : 'accessing' }
GtPdfwFontFace >> familyName [
	^familyName
]

{ #category : 'accessing' }
GtPdfwFontFace >> file [
	^file
]

{ #category : 'glyphs' }
GtPdfwFontFace >> glyphOf: aCharacter [
	"WRITER.md §W7.2: a character outside the coverage has no glyph, as if the cmap did not map it"
	^(coverage includes: aCharacter)
		ifTrue: [file glyphOf: aCharacter]
		ifFalse: [0]
]

{ #category : 'glyph runs' }
GtPdfwFontFace >> glyphRunFor: aString size: aNumber [
	"WRITER.md §W7.3: one entry per character"
	| missing entries |
	missing := OrderedCollection new.
	entries := aString asArray
				collect: [:each | self entryFor: each missing: missing].
	^GtPdfwGlyphRun
		face: self
		size: aNumber
		entries: entries
		missingCharacters: missing asArray
]

{ #category : 'views' }
GtPdfwFontFace >> gtCharacterMapFor: aView [
	<gtView>
	^(aView forward)
		title: 'Character map';
		question: 'Which glyph, with which advance, does this face give each character?';
		priority: 30;
		object: [file];
		view: #gtCharacterMapFor:
]

{ #category : 'views' }
GtPdfwFontFace >> gtGlyphsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Glyphs';
		question: 'What do the outlines of the glyphs of this face look like?';
		priority: 40;
		object: [file];
		view: #gtGlyphsFor:
]

{ #category : 'views' }
GtPdfwFontFace >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'Which face is this, with which metrics in thousandths of an em?';
		priority: 10;
		items: 
				[
				{'PostScript name' -> self postScriptName.
				'Family' -> familyName.
				'Weight' -> weight.
				'Italic' -> isItalic.
				'Units per em' -> self unitsPerEm.
				'Glyphs' -> self numberOfGlyphs.
				'Ascender' -> (GtPdfwDescriptionText real: self ascender).
				'Descender' -> (GtPdfwDescriptionText real: self descender).
				'Line gap' -> (GtPdfwDescriptionText real: self lineGap).
				'Cap height' -> (GtPdfwDescriptionText real: self capHeight).
				'Italic angle' -> (GtPdfwDescriptionText real: self italicAngle).
				'Fixed pitch' -> self isFixedPitch.
				'fsType' -> file fsType.
				'Bounding box' -> (GtPdfwDescriptionText reals: self boundingBox).
				'Missing glyphs' -> missingGlyphPolicy.
				'Widths' -> widthRule.
				'Coverage' -> coverage.
				'File' -> file}];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfwFontFace >> gtTablesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Tables';
		question: 'Which tables does the font file of this face have, at which offsets, with which lengths and checksums?';
		priority: 20;
		object: [file];
		view: #gtTablesFor:
]

{ #category : 'initialization' }
GtPdfwFontFace >> initialize [
	super initialize.
	missingGlyphPolicy := GtPdfwNotdefForMissingGlyphs new.
	widthRule := GtPdfwRoundedWidths new.
	coverage := GtPdfwFullCoverage new
]

{ #category : 'metrics' }
GtPdfwFontFace >> isFixedPitch [
	^file isFixedPitch
]

{ #category : 'accessing' }
GtPdfwFontFace >> isItalic [
	^isItalic
]

{ #category : 'metrics' }
GtPdfwFontFace >> italicAngle [
	^file italicAngle
]

{ #category : 'metrics' }
GtPdfwFontFace >> lineGap [
	^self thousandthsOf: file lineGap
]

{ #category : 'accessing' }
GtPdfwFontFace >> numberOfGlyphs [
	^file numberOfGlyphs
]

{ #category : 'glyphs' }
GtPdfwFontFace >> outlineOf: aGlyph [
	^file outlineOf: aGlyph
]

{ #category : 'accessing' }
GtPdfwFontFace >> postScriptName [
	^file postScriptName
]

{ #category : 'printing' }
GtPdfwFontFace >> printOn: aStream [
	aStream nextPutAll: self postScriptName
]

{ #category : 'initialization' }
GtPdfwFontFace >> setCoverage: aCharacterCoverage [
	coverage := aCharacterCoverage
]

{ #category : 'initialization' }
GtPdfwFontFace >> setFile: aTrueTypeFile familyName: aString weight: aNumber italic: aBoolean [
	file := aTrueTypeFile.
	familyName := aString.
	weight := aNumber.
	isItalic := aBoolean
]

{ #category : 'initialization' }
GtPdfwFontFace >> setMissingGlyphPolicy: aMissingGlyphPolicy [
	missingGlyphPolicy := aMissingGlyphPolicy
]

{ #category : 'initialization' }
GtPdfwFontFace >> setWidthRule: aWidthRule [
	widthRule := aWidthRule
]

{ #category : 'ston persistence' }
GtPdfwFontFace >> stonOn: aSTONWriter [
	"WRITER.md §W11.7: a GT face is cached by its family, weight and style; fromSton: answers the shared face, so only shared faces can be cached"
	(GtPdfwFonts includesFace: self)
		ifFalse: 
			[GtPdfwWriterError
				signal: 'Only the shared faces of GtPdfwFonts can be cached, not a configured or unshared '
						, self postScriptName].
	aSTONWriter writeObject: self
		streamMap: 
			[:aDictionary |
			aDictionary
				at: #family put: familyName;
				at: #weight put: weight;
				at: #italic put: isItalic]
]

{ #category : 'glyphs' }
GtPdfwFontFace >> textOfGlyph: aGlyph [
	^file textOfGlyph: aGlyph
]

{ #category : 'metrics' }
GtPdfwFontFace >> thousandthsOf: aNumber [
	^widthRule thousandthsOf: aNumber unitsPerEm: file unitsPerEm
]

{ #category : 'accessing' }
GtPdfwFontFace >> unitsPerEm [
	^file unitsPerEm
]

{ #category : 'accessing' }
GtPdfwFontFace >> weight [
	^weight
]

{ #category : 'metrics' }
GtPdfwFontFace >> widthOfCharacter: aCharacter [
	"The width the layout measures: a character the cmap does not map has the missing-glyph policy's advance"
	| glyph |
	glyph := self glyphOf: aCharacter.
	^glyph = 0
		ifTrue: [self thousandthsOf: (missingGlyphPolicy advanceIn: self)]
		ifFalse: [self widthOfGlyph: glyph]
]

{ #category : 'metrics' }
GtPdfwFontFace >> widthOfGlyph: aGlyph [
	^self thousandthsOf: (file advanceOf: aGlyph)
]

{ #category : 'copying' }
GtPdfwFontFace >> withCoverage: aCharacterCoverage [
	"Faces are shared (GtPdfwFonts): a coverage gives a new face on the same file, with its own font resource; configure a face once and reuse the answer"
	^self copy setCoverage: aCharacterCoverage
]

{ #category : 'copying' }
GtPdfwFontFace >> withMissingGlyphPolicy: aMissingGlyphPolicy [
	"Faces are shared (GtPdfwFonts): a policy gives a new face on the same file, with its own font resource; configure a face once and reuse the answer"
	^self copy setMissingGlyphPolicy: aMissingGlyphPolicy
]

{ #category : 'copying' }
GtPdfwFontFace >> withWidthRule: aWidthRule [
	"Faces are shared (GtPdfwFonts): a width rule gives a new face on the same file, with its own font resource; configure a face once and reuse the answer"
	^self copy setWidthRule: aWidthRule
]
