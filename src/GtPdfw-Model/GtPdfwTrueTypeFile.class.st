"
I read a TrueType file from its bytes: the tables GtPdfw needs, the metrics in font units, the names, the character map, the glyph intervals, the components of composite glyphs and the outlines. My views show the summary, the tables, the character map and the glyphs.
"
Class {
	#name : 'GtPdfwTrueTypeFile',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'tableRecords',
		'unitsPerEm',
		'boundingBox',
		'indexToLocFormat',
		'ascender',
		'descender',
		'lineGap',
		'numberOfHMetrics',
		'numberOfGlyphs',
		'advances',
		'leftSideBearings',
		'italicAngle',
		'isFixedPitch',
		'weightClass',
		'fsType',
		'capHeight',
		'postScriptName',
		'familyName',
		'characterMapChoice',
		'characterMap',
		'lowestCodePoints',
		'glyphOffsets'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTrueTypeFile class >> bytes: aByteArray [
	^self new setBytes: aByteArray asByteArray
		requiredTables: self requiredTables
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile class >> requiredTables [
	^#('head' 'hhea' 'maxp' 'hmtx' 'loca' 'glyf' 'cmap' 'name' 'post')
]

{ #category : 'instance creation' }
GtPdfwTrueTypeFile class >> subsetBytes: aByteArray [
	"WRITER.md §W7.1: a subset written by §W7.6 has no cmap"
	^self new setBytes: aByteArray asByteArray
		requiredTables: (self requiredTables copyWithout: 'cmap')
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> advanceOf: aGlyph [
	^advances at: aGlyph + 1
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> ascender [
	^ascender
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> boundingBox [
	^boundingBox
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> byteAt: anOffset [
	^bytes at: anOffset + 1
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> capHeight [
	^capHeight
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> characterMapChoice [
	^characterMapChoice
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> checkEmbedding [
	"WRITER.md §W7.1, OpenType OS/2 fsType: bit 1 is restricted license embedding"
	(fsType bitAnd: 2) = 0
		ifFalse: 
			[GtPdfwUnsupportedFontError
				signal: 'Restricted embedding: OS/2 fsType ' , fsType printString]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> checkSfntVersion [
	"WRITER.md §W7.1: only TrueType outlines (sfnt version 16r00010000 or 'true')"
	| version |
	bytes size < 12
		ifTrue: 
			[GtPdfwUnsupportedFontError
				signal: 'Not a TrueType file: only ' , bytes size printString , ' bytes'].
	version := bytes copyFrom: 1 to: 4.
	version = 'OTTO' asByteArray
		ifTrue: 
			[GtPdfwUnsupportedFontError
				signal: 'A CFF-based OpenType file (OTTO) is not supported'].
	version = 'ttcf' asByteArray
		ifTrue: 
			[GtPdfwUnsupportedFontError
				signal: 'A font collection (ttcf) is not supported'].
	(version = #[0 1 0 0] or: [version = 'true' asByteArray])
		ifFalse: 
			[GtPdfwUnsupportedFontError
				signal: 'Not a TrueType file: sfnt version ' , version hex]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> checkTables: anArray [
	| missing |
	missing := anArray reject: [:each | self hasTable: each].
	missing isEmpty
		ifFalse: 
			[GtPdfwUnsupportedFontError
				signal: 'Missing TrueType tables: ' , (' ' join: missing)]
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> codePoints [
	^characterMap keys asSortedCollection asArray
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> componentArgumentsAt: aPosition flags: aFlags [
	"TrueType glyf: x/y offsets (ARGS_ARE_XY_VALUES) are signed, point numbers unsigned"
	| areWords areOffsets |
	areWords := (aFlags bitAnd: 16r0001) ~= 0.
	areOffsets := (aFlags bitAnd: 16r0002) ~= 0.
	^areWords
		ifTrue: 
			[areOffsets
				ifTrue: 
					[
					{self signedShortAt: aPosition.
					self signedShortAt: aPosition + 2}]
				ifFalse: 
					[
					{self unsignedShortAt: aPosition.
					self unsignedShortAt: aPosition + 2}]]
		ifFalse: 
			[areOffsets
				ifTrue: 
					[
					{self signedByteAt: aPosition.
					self signedByteAt: aPosition + 1}]
				ifFalse: 
					[
					{self byteAt: aPosition.
					self byteAt: aPosition + 1}]]
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> componentAt: aPosition glyphOffset: aGlyphOffset [
	| flags arguments transformPosition |
	flags := self unsignedShortAt: aPosition.
	arguments := self componentArgumentsAt: aPosition + 4 flags: flags.
	transformPosition := aPosition + 4
				+ ((flags bitAnd: 16r0001) ~= 0 ifTrue: [4] ifFalse: [2]).
	^GtPdfwGlyphComponent
		glyphIndex: (self unsignedShortAt: aPosition + 2)
		indexOffset: aPosition + 2 - aGlyphOffset
		flags: flags
		arguments: arguments
		transform: (self componentTransformAt: transformPosition flags: flags)
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> componentSizeOfFlags: aFlags [
	"TrueType glyf: flags and index (4), arguments (4 with ARG_1_AND_2_ARE_WORDS, else 2), then a scale (2), an x and y scale (4) or a 2x2 transform (8)"
	^4 + ((aFlags bitAnd: 16r0001) ~= 0 ifTrue: [4] ifFalse: [2])
		+ (self transformSizeOfFlags: aFlags)
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> componentTransformAt: aPosition flags: aFlags [
	"TrueType glyf: WE_HAVE_A_SCALE (16r0008), WE_HAVE_AN_X_AND_Y_SCALE (16r0040), WE_HAVE_A_TWO_BY_TWO (16r0080), in F2Dot14"
	(aFlags bitAnd: 16r0008) ~= 0
		ifTrue: 
			[| scale |
			scale := self f2Dot14At: aPosition.
			^
			{scale.
			0.
			0.
			scale}].
	(aFlags bitAnd: 16r0040) ~= 0
		ifTrue: 
			[^
			{self f2Dot14At: aPosition.
			0.
			0.
			self f2Dot14At: aPosition + 2}].
	(aFlags bitAnd: 16r0080) ~= 0
		ifTrue: 
			[^
			{self f2Dot14At: aPosition.
			self f2Dot14At: aPosition + 2.
			self f2Dot14At: aPosition + 4.
			self f2Dot14At: aPosition + 6}].
	^#(1 0 0 1)
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> componentsAt: aGlyphOffset [
	"TrueType glyf: components follow the 10-byte header while MORE_COMPONENTS (16r0020) is set"
	| components position hasMore |
	components := OrderedCollection new.
	position := aGlyphOffset + 10.
	hasMore := true.
	[hasMore] whileTrue: 
			[| flags |
			flags := self unsignedShortAt: position.
			components add: (self componentAt: position glyphOffset: aGlyphOffset).
			position := position + (self componentSizeOfFlags: flags).
			hasMore := (flags bitAnd: 16r0020) ~= 0].
	^components asArray
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> componentsOf: aGlyph [
	^(self isCompositeGlyph: aGlyph)
		ifTrue: [self componentsAt: (self glyphIntervalOf: aGlyph) first - 1]
		ifFalse: [#()]
]

{ #category : 'outlines' }
GtPdfwTrueTypeFile >> contoursOf: aGlyph [
	"WRITER.md §W7.7: composite glyphs are flattened with their offsets and transforms"
	^self contoursOf: aGlyph within: #()
]

{ #category : 'private' }
GtPdfwTrueTypeFile >> contoursOf: aGlyph within: aCollectionOfGlyphs [
	"aCollectionOfGlyphs are the composite glyphs being flattened: a component among them would make the flattening endless"
	| interval |
	(aCollectionOfGlyphs includes: aGlyph)
		ifTrue: 
			[GtPdfwUnsupportedFontError
				signal: 'The composite glyph ' , aCollectionOfGlyphs last printString
						, ' refers to glyph ' , aGlyph printString
						, ', which contains it'].
	interval := self glyphIntervalOf: aGlyph.
	interval size < 10 ifTrue: [^#()].
	^(self isCompositeGlyph: aGlyph)
		ifTrue: 
			[(self componentsOf: aGlyph) flatCollect: 
					[:component |
					(self contoursOf: component glyphIndex
						within: aCollectionOfGlyphs , {aGlyph})
							collect: [:each | each transformedBy: component matrix]]]
		ifFalse: 
			[self simpleContoursAt: interval first - 1
				count: (self signedShortAt: interval first - 1)]
]

{ #category : 'outlines' }
GtPdfwTrueTypeFile >> coordinatesOf: aCollectionOfFlags at: aPosition shortBit: aShortBit sameBit: aSameBit [
	"TrueType glyf: a short coordinate is one byte, positive when the same-bit is set; a long one is a signed word, or the previous value again when the same-bit is set. Answers the coordinates -> the position after them"
	| position value coordinates |
	position := aPosition.
	value := 0.
	coordinates := aCollectionOfFlags asArray collect: 
					[:flag |
					(flag bitAnd: aShortBit) ~= 0
						ifTrue: 
							[| delta |
							delta := self byteAt: position.
							position := position + 1.
							value := (flag bitAnd: aSameBit) ~= 0
										ifTrue: [value + delta]
										ifFalse: [value - delta]]
						ifFalse: 
							[(flag bitAnd: aSameBit) = 0
								ifTrue: 
									[value := value + (self signedShortAt: position).
									position := position + 2]].
					value].
	^coordinates -> position
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> descender [
	^descender
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> f2Dot14At: anOffset [
	"TrueType F2Dot14: a signed 2.14 fixed-point number"
	^(self signedShortAt: anOffset) / 16384
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> familyName [
	^familyName
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> fsType [
	^fsType
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> glyphAt: anOffset delta: anInteger [
	| glyph |
	glyph := self unsignedShortAt: anOffset.
	^glyph = 0 ifTrue: [0] ifFalse: [glyph + anInteger bitAnd: 16rFFFF]
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> glyphBytesOf: aGlyph [
	| interval |
	interval := self glyphIntervalOf: aGlyph.
	^bytes copyFrom: interval first to: interval last
]

{ #category : 'views' }
GtPdfwTrueTypeFile >> glyphElementOf: aGlyph [
	| element |
	element := GtPdfwGlyphOutlineElement outline: (self outlineOf: aGlyph)
				unitsPerEm: unitsPerEm.
	element when: BlClickEvent
		do: 
			[:anEvent |
			anEvent consumed: true.
			anEvent currentTarget phlow spawnObject: anEvent currentTarget outline].
	^element
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> glyphIntervalOf: aGlyph [
	"WRITER.md §W1: glyph data stays a 1-based byte interval of the file"
	| glyf |
	glyf := self offsetOf: 'glyf'.
	^glyf + (glyphOffsets at: aGlyph + 1) + 1
		to: glyf + (glyphOffsets at: aGlyph + 2)
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> glyphOf: aCharacter [
	"WRITER.md §W7.2: 0 (.notdef) when the cmap does not map the character"
	^characterMap at: aCharacter asInteger ifAbsent: [0]
]

{ #category : 'views' }
GtPdfwTrueTypeFile >> glyphRows [
	^(0 to: numberOfGlyphs - 1 by: 16)
		collect: [:each | (each to: (each + 15 min: numberOfGlyphs - 1)) asArray]
]

{ #category : 'views' }
GtPdfwTrueTypeFile >> gtCharacterMapFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Character map';
		question: 'Which glyph, with which advance, does the cmap give each character?';
		priority: 30;
		items: [self codePoints];
		column: 'Code point'
			text: [:each | GtPdfwDescriptionText codePoint: each]
			width: 90;
		column: 'Character'
			text: [:each | String with: (Character value: each)]
			width: 70;
		column: 'Glyph'
			text: [:each | characterMap at: each]
			width: 70;
		column: 'Advance' text: [:each | self advanceOf: (characterMap at: each)];
		send: [:each | self outlineOf: (characterMap at: each)]
]

{ #category : 'views' }
GtPdfwTrueTypeFile >> gtGlyphsFor: aView [
	<gtView>
	^(aView list)
		title: 'Glyphs';
		question: 'What do the outlines of the glyphs look like, in glyph order?';
		priority: 40;
		items: [self glyphRows];
		itemStencil: 
				[(BlElement new)
					layout: BlLinearLayout horizontal;
					constraintsDo: 
							[:c |
							c horizontal matchParent.
							c vertical fitContent];
					yourself];
		itemDataBinder: 
				[:anElement :aRow |
				anElement
					removeChildren;
					addChildren: (aRow collect: [:each | self glyphElementOf: each])];
		send: [:aRow | aRow collect: [:each | self outlineOf: each]]
]

{ #category : 'views' }
GtPdfwTrueTypeFile >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'Which font is this, with which units per em, glyph count, metrics and embedding rights?';
		priority: 10;
		items: [self summaryItems];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfwTrueTypeFile >> gtTablesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Tables';
		question: 'Which tables does this font file have, at which offsets, with which lengths and checksums?';
		priority: 20;
		items: [tableRecords];
		column: 'Tag'
			text: [:each | each tag]
			width: 60;
		column: 'Offset'
			text: [:each | each offset]
			width: 80;
		column: 'Length'
			text: [:each | each length]
			width: 80;
		column: 'Checksum' text: [:each | each checksumString]
]

{ #category : 'tables' }
GtPdfwTrueTypeFile >> hasTable: aTag [
	^tableRecords anySatisfy: [:each | each tag = aTag]
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> indexToLocFormat [
	^indexToLocFormat
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> isCompositeGlyph: aGlyph [
	"TrueType glyf: a composite glyph has a negative numberOfContours"
	| interval |
	interval := self glyphIntervalOf: aGlyph.
	^interval size >= 10 and: [(self signedShortAt: interval first - 1) < 0]
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> isFixedPitch [
	^isFixedPitch
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> italicAngle [
	^italicAngle
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> leftSideBearingOf: aGlyph [
	^leftSideBearings at: aGlyph + 1
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> lineGap [
	^lineGap
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> nameRecords [
	| name storage |
	name := self offsetOf: 'name'.
	storage := name + (self unsignedShortAt: name + 4).
	^(1 to: (self unsignedShortAt: name + 2)) collect: 
			[:index |
			| record platform start |
			record := name + 6 + (12 * (index - 1)).
			platform := self unsignedShortAt: record.
			start := storage + (self unsignedShortAt: record + 10).
			GtPdfwTrueTypeNameRecord
				platform: platform
				encoding: (self unsignedShortAt: record + 2)
				language: (self unsignedShortAt: record + 4)
				nameId: (self unsignedShortAt: record + 6)
				string: (self stringOf: (bytes copyFrom: start + 1
								to: start + (self unsignedShortAt: record + 8))
						platform: platform)]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> nameWithId: anInteger in: aCollection ifNone: aBlock [
	"WRITER.md §W7.1: platform 3 encoding 1 language 16r409, else any platform 3 encoding 1, else platform 1 encoding 0"
	| candidates |
	candidates := aCollection select: [:each | each nameId = anInteger].
	^(candidates detect: [:each | each isWindowsUnicodeEnglish]
		ifNone: 
			[candidates detect: [:each | each isWindowsUnicode]
				ifNone: [candidates detect: [:each | each isMacRoman] ifNone: [^aBlock value]]])
			string
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> numberOfGlyphs [
	^numberOfGlyphs
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> numberOfHMetrics [
	^numberOfHMetrics
]

{ #category : 'tables' }
GtPdfwTrueTypeFile >> offsetOf: aTag [
	^(self recordOf: aTag) offset
]

{ #category : 'outlines' }
GtPdfwTrueTypeFile >> outlineOf: aGlyph [
	^GtPdfwGlyphOutline glyph: aGlyph contours: (self contoursOf: aGlyph)
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> postScriptName [
	^postScriptName
]

{ #category : 'printing' }
GtPdfwTrueTypeFile >> printOn: aStream [
	aStream
		nextPutAll: postScriptName;
		nextPutAll: ', ';
		print: numberOfGlyphs;
		nextPutAll: ' glyphs'
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readCharacterMap [
	characterMapChoice := 'none'.
	characterMap := (self hasTable: 'cmap')
				ifTrue: [self readSupportedCharacterMap]
				ifFalse: [Dictionary new].
	lowestCodePoints := Dictionary new.
	characterMap keysAndValuesDo: 
			[:codePoint :glyph |
			lowestCodePoints at: glyph
				put: ((lowestCodePoints at: glyph ifAbsent: [codePoint]) min: codePoint)]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readFormat12At: anOffset [
	"TrueType cmap format 12: groups of consecutive code points mapped to consecutive glyphs"
	| map |
	map := Dictionary new.
	0 to: (self unsignedLongAt: anOffset + 12) - 1
		do: 
			[:group |
			| record start firstGlyph |
			record := anOffset + 16 + (12 * group).
			start := self unsignedLongAt: record.
			firstGlyph := self unsignedLongAt: record + 8.
			start to: (self unsignedLongAt: record + 4)
				do: 
					[:codePoint |
					| glyph |
					glyph := firstGlyph + codePoint - start.
					glyph = 0 ifFalse: [map at: codePoint put: glyph]]].
	^map
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readFormat4At: anOffset [
	"TrueType cmap format 4: segments of end codes, start codes, deltas and range offsets; glyph 0 is no mapping"
	| map segmentsTimesTwo ends starts deltas ranges |
	map := Dictionary new.
	segmentsTimesTwo := self unsignedShortAt: anOffset + 6.
	ends := anOffset + 14.
	starts := ends + segmentsTimesTwo + 2.
	deltas := starts + segmentsTimesTwo.
	ranges := deltas + segmentsTimesTwo.
	0 to: segmentsTimesTwo // 2 - 1
		do: 
			[:segment |
			| start delta rangeOffset |
			start := self unsignedShortAt: starts + (2 * segment).
			delta := self signedShortAt: deltas + (2 * segment).
			rangeOffset := self unsignedShortAt: ranges + (2 * segment).
			start to: ((self unsignedShortAt: ends + (2 * segment)) min: 16rFFFE)
				do: 
					[:codePoint |
					| glyph |
					glyph := rangeOffset = 0
								ifTrue: [codePoint + delta bitAnd: 16rFFFF]
								ifFalse: 
									[self
										glyphAt: ranges + (2 * segment) + rangeOffset + (2 * (codePoint - start))
										delta: delta].
					glyph = 0 ifFalse: [map at: codePoint put: glyph]]].
	^map
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readGlyphOffsets [
	"TrueType loca: short offsets are half the byte offset (indexToLocFormat 0), long ones the offset itself"
	| loca |
	loca := self offsetOf: 'loca'.
	glyphOffsets := (0 to: numberOfGlyphs) collect: 
					[:glyph |
					indexToLocFormat = 0
						ifTrue: [2 * (self unsignedShortAt: loca + (2 * glyph))]
						ifFalse: [self unsignedLongAt: loca + (4 * glyph)]]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readHead [
	| head |
	head := self offsetOf: 'head'.
	unitsPerEm := self unsignedShortAt: head + 18.
	boundingBox := #(36 38 40 42)
				collect: [:each | self signedShortAt: head + each].
	indexToLocFormat := self signedShortAt: head + 50
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readHorizontalHeader [
	| hhea |
	hhea := self offsetOf: 'hhea'.
	ascender := self signedShortAt: hhea + 4.
	descender := self signedShortAt: hhea + 6.
	lineGap := self signedShortAt: hhea + 8.
	numberOfHMetrics := self unsignedShortAt: hhea + 34
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readHorizontalMetrics [
	"TrueType hmtx: glyphs after numberOfHMetrics repeat the last advance and have only a left side bearing"
	| hmtx |
	hmtx := self offsetOf: 'hmtx'.
	advances := (0 to: numberOfGlyphs - 1) collect: 
					[:glyph |
					self unsignedShortAt: hmtx + (4 * (glyph min: numberOfHMetrics - 1))].
	leftSideBearings := (0 to: numberOfGlyphs - 1) collect: 
					[:glyph |
					glyph < numberOfHMetrics
						ifTrue: [self signedShortAt: hmtx + (4 * glyph) + 2]
						ifFalse: 
							[self signedShortAt: hmtx + (4 * numberOfHMetrics)
										+ (2 * (glyph - numberOfHMetrics))]]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readNames [
	"WRITER.md §W7.1: without a PostScript name (ID 6), the family name (ID 1) without spaces"
	| records |
	records := self nameRecords.
	familyName := self
				nameWithId: 1
				in: records
				ifNone: [''].
	postScriptName := self
				nameWithId: 6
				in: records
				ifNone: [familyName reject: [:each | each = Character space]]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readOs2 [
	"WRITER.md §W7.1: sCapHeight exists from OS/2 version 2; otherwise the ascender is the cap height"
	(self hasTable: 'OS/2')
		ifTrue: 
			[| os2 |
			os2 := self offsetOf: 'OS/2'.
			weightClass := self unsignedShortAt: os2 + 4.
			fsType := self unsignedShortAt: os2 + 8.
			capHeight := (self unsignedShortAt: os2) >= 2
						ifTrue: [self signedShortAt: os2 + 88]
						ifFalse: [ascender]]
		ifFalse: 
			[weightClass := 400.
			fsType := 0.
			capHeight := ascender]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readPost [
	"TrueType post: the italic angle is a 16.16 fixed-point number of degrees"
	| post |
	post := self offsetOf: 'post'.
	italicAngle := (self signedLongAt: post + 4) / 65536.
	isFixedPitch := (self unsignedLongAt: post + 12) ~= 0
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readSupportedCharacterMap [
	"WRITER.md §W7.1: the first of (3,10) format 12, (3,1) format 4, (0,4) format 12, (0,3) format 4"
	| cmap subtables |
	cmap := self offsetOf: 'cmap'.
	subtables := (1 to: (self unsignedShortAt: cmap + 2)) collect: 
					[:index |
					| record |
					record := cmap + 4 + (8 * (index - 1)).

					{self unsignedShortAt: record.
					self unsignedShortAt: record + 2.
					cmap + (self unsignedLongAt: record + 4)}].
	#(#(3 10 12) #(3 1 4) #(0 4 12) #(0 3 4)) do: 
			[:choice |
			subtables do: 
					[:each |
					((each first = choice first and: [each second = choice second])
						and: [(self unsignedShortAt: each third) = choice third])
							ifTrue: 
								[characterMapChoice := '(' , choice first printString , ','
											, choice second printString , ') format '
											, choice third printString.
								^choice third = 4
									ifTrue: [self readFormat4At: each third]
									ifFalse: [self readFormat12At: each third]]]].
	^GtPdfwUnsupportedFontError
		signal: 'No supported cmap subtable: (3,10) format 12, (3,1) format 4, (0,4) format 12 or (0,3) format 4'
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> readTableRecords [
	^(1 to: (self unsignedShortAt: 4)) collect: 
			[:index |
			| record |
			record := 12 + (16 * (index - 1)).
			GtPdfwTrueTypeTableRecord
				tag: (self tagAt: record)
				checksum: (self unsignedLongAt: record + 4)
				offset: (self unsignedLongAt: record + 8)
				length: (self unsignedLongAt: record + 12)]
]

{ #category : 'tables' }
GtPdfwTrueTypeFile >> recordOf: aTag [
	^tableRecords detect: [:each | each tag = aTag]
]

{ #category : 'initialization' }
GtPdfwTrueTypeFile >> setBytes: aByteArray requiredTables: anArray [
	bytes := aByteArray.
	self checkSfntVersion.
	tableRecords := self readTableRecords.
	self checkTables: anArray.
	self readHead.
	self readHorizontalHeader.
	numberOfGlyphs := self unsignedShortAt: (self offsetOf: 'maxp') + 4.
	self readHorizontalMetrics.
	self readPost.
	self readOs2.
	self checkEmbedding.
	self readNames.
	self readCharacterMap.
	self readGlyphOffsets
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> signedByteAt: anOffset [
	| value |
	value := self byteAt: anOffset.
	^value >= 128 ifTrue: [value - 256] ifFalse: [value]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> signedLongAt: anOffset [
	| value |
	value := self unsignedLongAt: anOffset.
	^value >= 16r80000000 ifTrue: [value - 16r100000000] ifFalse: [value]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> signedShortAt: anOffset [
	| value |
	value := self unsignedShortAt: anOffset.
	^value >= 16r8000 ifTrue: [value - 16r10000] ifFalse: [value]
]

{ #category : 'outlines' }
GtPdfwTrueTypeFile >> simpleContoursAt: aGlyphOffset count: aContourCount [
	"TrueType glyf: end points of the contours, instructions, flags (with repeats), then x and y coordinates as deltas"
	| endPoints pointCount position flags xs ys points start |
	endPoints := (0 to: aContourCount - 1)
				collect: [:each | self unsignedShortAt: aGlyphOffset + 10 + (2 * each)].
	pointCount := endPoints isEmpty ifTrue: [0] ifFalse: [endPoints last + 1].
	position := aGlyphOffset + 12 + (2 * aContourCount)
				+ (self unsignedShortAt: aGlyphOffset + 10 + (2 * aContourCount)).
	flags := OrderedCollection new.
	[flags size < pointCount] whileTrue: 
			[| flag |
			flag := self byteAt: position.
			position := position + 1.
			flags add: flag.
			(flag bitAnd: 16r08) ~= 0
				ifTrue: 
					[(self byteAt: position) timesRepeat: [flags add: flag].
					position := position + 1]].
	xs := self
				coordinatesOf: flags
				at: position
				shortBit: 16r02
				sameBit: 16r10.
	ys := self
				coordinatesOf: flags
				at: xs value
				shortBit: 16r04
				sameBit: 16r20.
	points := (1 to: pointCount) collect: 
					[:each |
					GtPdfwGlyphPoint point: (xs key at: each) @ (ys key at: each)
						isOnCurve: ((flags at: each) bitAnd: 16r01) ~= 0].
	start := 1.
	^endPoints collect: 
			[:each |
			| contour |
			contour := GtPdfwGlyphContour
						points: (points copyFrom: start to: each + 1).
			start := each + 2.
			contour]
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> stringOf: aByteArray platform: aPlatform [
	"TrueType name: Windows (3) and Unicode (0) strings are UTF-16BE, others one byte per character"
	^aPlatform = 1
		ifTrue: [aByteArray asString]
		ifFalse: [self utf16StringOf: aByteArray]
]

{ #category : 'views' }
GtPdfwTrueTypeFile >> summaryItems [
	^
	{'PostScript name' -> postScriptName.
	'Family name' -> familyName.
	'Units per em' -> unitsPerEm.
	'Glyphs' -> numberOfGlyphs.
	'Ascender' -> ascender.
	'Descender' -> descender.
	'Line gap' -> lineGap.
	'Cap height' -> capHeight.
	'Italic angle' -> (GtPdfwDescriptionText real: italicAngle).
	'Fixed pitch' -> isFixedPitch.
	'Weight class' -> weightClass.
	'fsType' -> fsType.
	'cmap' -> characterMapChoice.
	'Bounding box'
		-> (' ' join: (boundingBox collect: [:each | each printString])).
	'Bytes' -> bytes size}
]

{ #category : 'tables' }
GtPdfwTrueTypeFile >> tableBytesOf: aTag [
	| record |
	record := self recordOf: aTag.
	^bytes copyFrom: record offset + 1 to: record offset + record length
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> tableRecords [
	^tableRecords
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> tagAt: anOffset [
	^(bytes copyFrom: anOffset + 1 to: anOffset + 4) asString
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> textOfGlyph: aGlyph [
	"WRITER.md §W7.2: the lowest code point the cmap maps to the glyph"
	^lowestCodePoints
		at: aGlyph
		ifPresent: [:codePoint | String with: (Character value: codePoint)]
		ifAbsent: ['']
]

{ #category : 'glyphs' }
GtPdfwTrueTypeFile >> transformSizeOfFlags: aFlags [
	(aFlags bitAnd: 16r0008) ~= 0 ifTrue: [^2].
	(aFlags bitAnd: 16r0040) ~= 0 ifTrue: [^4].
	(aFlags bitAnd: 16r0080) ~= 0 ifTrue: [^8].
	^0
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> unitsPerEm [
	^unitsPerEm
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> unsignedLongAt: anOffset [
	^bytes unsignedLongAt: anOffset + 1 bigEndian: true
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> unsignedShortAt: anOffset [
	"anOffset is 0-based, as offsets in TrueType tables are"
	^bytes unsignedShortAt: anOffset + 1 bigEndian: true
]

{ #category : 'reading' }
GtPdfwTrueTypeFile >> utf16StringOf: aByteArray [
	| units index |
	units := (1 to: aByteArray size // 2)
				collect: [:each | (aByteArray at: 2 * each - 1) * 256 + (aByteArray at: 2 * each)].
	index := 1.
	^String streamContents: 
			[:aStream |
			[index <= units size] whileTrue: 
					[| unit |
					unit := units at: index.
					index := index + 1.
					((unit between: 16rD800 and: 16rDBFF) and: [index <= units size])
						ifTrue: 
							[aStream
								nextPut: (Character value: 16r10000 + (unit - 16rD800 bitShift: 10)
												+ ((units at: index) - 16rDC00)).
							index := index + 1]
						ifFalse: [aStream nextPut: (Character value: unit)]]]
]

{ #category : 'accessing' }
GtPdfwTrueTypeFile >> weightClass [
	^weightClass
]
