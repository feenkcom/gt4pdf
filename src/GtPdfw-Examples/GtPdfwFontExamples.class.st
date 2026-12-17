"
I show the faces GT ships, glyph runs, codes, subsets, ToUnicode CMaps and glyph outlines, with the facts of EXPECTED-FACTS.md W3.
"
Class {
	#name : 'GtPdfwFontExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'examples' }
GtPdfwFontExamples >> adieresisClosesOverItsComponents [
	<gtExample>
	| closures |
	closures := self sixFaces collect: 
					[:each |
					| face subset |
					face := each value.
					subset := GtPdfwFontSubset face: face codeGlyphs: #(58).

					{each key.
					face glyphOf: (Character value: 16rC4).
					(face componentsOf: 58) collect: 
							[:component |
							
							{component glyphIndex.
							component flags}].
					subset glyphs.
					(subset file componentsOf: 1) collect: [:component | component glyphIndex]}].
	self assert: closures
		equals: #(#('sansRegular' 58 #(#(2 16r0226) #(1800 16r0007)) #(0 58 2 1800) #(2 3)) #('sansItalic' 58 #(#(2 16r0226) #(768 16r0007)) #(0 58 2 768) #(2 3)) #('sansBold' 58 #(#(2 16r0226) #(1800 16r0007)) #(0 58 2 1800) #(2 3)) #('sansBoldItalic' 58 #(#(2 16r0226) #(768 16r0007)) #(0 58 2 768) #(2 3)) #('monoRegular' 58 #(#(2 16r0226) #(1279 16r0006)) #(0 58 2 1279) #(2 3)) #('monoBold' 58 #(#(2 16r0226) #(1279 16r0006)) #(0 58 2 1279) #(2 3))).
	^closures
]

{ #category : 'examples' }
GtPdfwFontExamples >> cffFile [
	<gtExample>
	| error |
	error := self
				unsupportedFontErrorOf: 'OTTO' asByteArray , (ByteArray new: 8).
	self assert: error messageText
		equals: 'A CFF-based OpenType file (OTTO) is not supported'.
	^error
]

{ #category : 'examples' }
GtPdfwFontExamples >> compositeGlyphThatContainsItself [
	"WRITER.md §W7.7: a malformed font whose composite glyph is one of its own components cannot be flattened: an error, not an endless recursion. Glyph 54 of Source Sans Pro Regular gets itself as its first component, in memory only"
	<gtExample>
	| file bytes patched error |
	file := GtPdfwFonts sansRegular file.
	bytes := file bytes copy.
	bytes
		unsignedShortAt: (file glyphIntervalOf: 54) first + 12
		put: 54
		bigEndian: true.
	patched := GtPdfwTrueTypeFile bytes: bytes.
	self
		assert: ((patched componentsOf: 54) collect: [:each | each glyphIndex])
				asArray
		equals: #(54 1781).
	error := self errorOf: [patched outlineOf: 54].
	self assert: error messageText
		equals: 'The composite glyph 54 refers to glyph 54, which contains it'.
	^error
]

{ #category : 'examples' }
GtPdfwFontExamples >> emptyGlyphOutline [
	<gtExample>
	| outline |
	outline := GtPdfwFonts sansRegular
				outlineOf: (GtPdfwFonts sansRegular glyphOf: Character space).
	self assert: outline isEmpty.
	self assert: outline bounds equals: (0 @ 0 corner: 0 @ 0).
	^outline
]

{ #category : 'support' }
GtPdfwFontExamples >> errorOf: aBlock [
	^
	[aBlock value.
	self assert: false description: 'a GtPdfwUnsupportedFontError was expected']
			on: GtPdfwUnsupportedFontError
			do: [:anError | anError]
]

{ #category : 'examples' }
GtPdfwFontExamples >> faceFacts [
	<gtExample>
	| faces |
	faces := self sixFaces.
	self assert: (faces collect: [:each | self factsOf: each value])
		equals: #(#('SourceSansPro-Regular' 1896 1000 984 -273 0 660 0 false 0 400 '(3,10) format 12' #(-454 -292 2159 968)) #('SourceSansPro-Italic' 856 1000 984 -273 0 660 -11 false 0 400 '(3,1) format 4' #(-211 -283 1106 969)) #('SourceSansPro-Bold' 1896 1000 984 -273 0 660 0 false 0 700 '(3,10) format 12' #(-457 -315 2157 1009)) #('SourceSansPro-BoldItalic' 856 1000 984 -273 0 660 -11 false 0 700 '(3,1) format 4' #(-215 -296 1167 1007)) #('SourceCodePro-Regular' 1564 1000 984 -273 0 660 0 true 0 400 '(3,10) format 12' #(-193 -454 793 1060)) #('SourceCodePro-Bold' 1564 1000 984 -273 0 660 0 true 0 700 '(3,10) format 12' #(-208 -454 808 1060))).
	^faces
]

{ #category : 'examples' }
GtPdfwFontExamples >> faceFiles [
	<gtExample>
	| faces |
	faces := self sixFaces.
	self
		assert: (faces collect: 
					[:each |
					
					{each key.
					each value file bytes size.
					GtPdfwWrittenFile md5Of: each value file bytes}])
		equals: #(#('sansRegular' 269108 'C1678B46F7DD3F50CEAC94ED4E0AD01A') #('sansItalic' 94816 '3D7CB86547CE5075625915F2E86D0687') #('sansBold' 267388 '8669B8706BBBDD1482E2FCCC4ED96850') #('sansBoldItalic' 94132 '38845DAEF5AC62CB403040D0017FDD0A') #('monoRegular' 192740 'B484B32FCEC981A533E3B9694953103B') #('monoBold' 191568 '03C11F6B0C0F707075D6483A78824C60')).
	^faces
]

{ #category : 'examples' }
GtPdfwFontExamples >> faceFromFile [
	<gtExample>
	| file face |
	file := FileLocator temp / 'gtpdfw' / 'fonts'
				/ 'SourceCodePro-Regular.ttf'.
	file parent ensureCreateDirectory.
	file ensureDelete.
	file
		binaryWriteStreamDo: [:aStream | aStream nextPutAll: GtPdfwFonts monoRegular file bytes].
	face := GtPdfwFontFace fromFile: file.
	self assert: face postScriptName equals: 'SourceCodePro-Regular'.
	self assert: face familyName equals: 'Source Code Pro'.
	self assert: face weight equals: 400.
	self assert: face isItalic not.
	self assert: (face glyphRunFor: 'Hello, World' size: 12) glyphs
		equals: (GtPdfwFonts monoRegular glyphRunFor: 'Hello, World' size: 12)
				glyphs.
	^face
]

{ #category : 'examples' }
GtPdfwFontExamples >> faceMetricsInThousandths [
	<gtExample>
	| face |
	face := self sansRegularFace.
	self assert: face ascender equals: 984.
	self assert: face descender equals: -273.
	self assert: face capHeight equals: 660.
	self assert: face boundingBox equals: #(-454 -292 2159 968).
	self assert: (face widthOfGlyph: 0) equals: 653.
	self assert: (face widthOfGlyph: 9) equals: 652.
	self assert: GtPdfwFonts sansItalic italicAngle equals: -11.
	^face
]

{ #category : 'examples' }
GtPdfwFontExamples >> faceWithUnitsPerEm2048 [
	"WRITER.md §W7.2: Source Sans Pro Regular with the unitsPerEm of its head table set to 2048, in memory only (no modified font file is written)"
	<gtExample>
	| bytes face |
	bytes := GtPdfwFonts sansRegular file bytes copy.
	bytes
		unsignedShortAt: (GtPdfwFonts sansRegular file offsetOf: 'head') + 18 + 1
		put: 2048
		bigEndian: true.
	face := GtPdfwFontFace file: (GtPdfwTrueTypeFile bytes: bytes).
	self assert: face unitsPerEm equals: 2048.
	^face
]

{ #category : 'support' }
GtPdfwFontExamples >> factsOf: aFace [
	| file |
	file := aFace file.
	^
	{file postScriptName.
	file numberOfGlyphs.
	file unitsPerEm.
	file ascender.
	file descender.
	file lineGap.
	file capHeight.
	file italicAngle.
	file isFixedPitch.
	file fsType.
	file weightClass.
	file characterMapChoice.
	file boundingBox}
]

{ #category : 'examples' }
GtPdfwFontExamples >> floorWidthsOfAFaceWithUnitsPerEm2048 [
	"The face of wholeThousandthsOfAFaceWithUnitsPerEm2048 with GtPdfwFloorWidths: every metric in thousandths, the layout, /DW, /W and the descriptor follow the rule"
	<gtExample>
	| face run resource dictionary descriptor |
	face := self faceWithUnitsPerEm2048 withWidthRule: GtPdfwFloorWidths new.
	run := face glyphRunFor: 'Hello, World' size: 12.
	self
		assert: (run entries collect: [:each | face widthOfGlyph: each glyph])
				asArray
		equals: #(318 242 124 124 264 121 97 383 264 169 124 270).
	self assert: run width equals: 30.
	self assert: (face widthOfCharacter: $l) equals: 124.
	resource := self resourceFor: 'Hello, World' in: face.
	dictionary := resource cidFontDictionaryNamed: 'TAG+SourceSansPro-Regular'.
	self assert: (dictionary at: 'DW') pdfBytes asString equals: '318'.
	self assert: (dictionary at: 'W') pdfBytes asString
		equals: '[1 [318 242 124 264 121 97 383 169 270]]'.
	descriptor := resource descriptorNamed: 'TAG+SourceSansPro-Regular'.
	self assert: (#('FontBBox' 'Ascent' 'Descent' 'CapHeight')
				collect: [:each | (descriptor at: each) pdfBytes asString])
		equals: #('[-222 -143 1054 472]' '480' '-134' '322').
	^run
]

{ #category : 'examples' }
GtPdfwFontExamples >> fontCollection [
	<gtExample>
	| error |
	error := self
				unsupportedFontErrorOf: 'ttcf' asByteArray , (ByteArray new: 8).
	self assert: error messageText
		equals: 'A font collection (ttcf) is not supported'.
	^error
]

{ #category : 'examples' }
GtPdfwFontExamples >> glyphOutlineElementDraws [
	<gtExample>
	| element form dark |
	element := GtPdfwGlyphOutlineElement outline: self outlineOfAdieresis
				unitsPerEm: 1000.
	form := GtPdfwPlayerExamples new formOf: element.
	dark := (0 to: form height - 1) select: 
					[:y |
					(0 to: form width - 1)
						anySatisfy: [:x | (form colorAt: x @ y) luminance < 0.5]].
	self assert: dark notEmpty.
	self assert: dark last < (form height * 3 / 4).
	self assert: dark first < (form height / 2).
	^element
]

{ #category : 'examples' }
GtPdfwFontExamples >> glyphRunFromGlyphs [
	<gtExample>
	| run |
	run := GtPdfwGlyphRun
				glyphs: #(9 32 39 39 42)
				face: GtPdfwFonts sansRegular
				size: 10.
	self assert: run string equals: 'Hello'.
	self assert: run width equals: (652 + 496 + 255 + 255 + 542) * 10 / 1000.
	self
		assert: (GtPdfwGlyphRun
				glyphs: #(0)
				face: GtPdfwFonts sansRegular
				size: 10) texts
		equals: #('').
	^run
]

{ #category : 'support' }
GtPdfwFontExamples >> headerBoxOf: aGlyph in: aTrueTypeFile [
	"TrueType glyf: xMin, yMin, xMax, yMax follow numberOfContours in the glyph header"
	| offset |
	offset := (aTrueTypeFile glyphIntervalOf: aGlyph) first - 1.
	^(aTrueTypeFile signedShortAt: offset + 2)
		@ (aTrueTypeFile signedShortAt: offset + 4)
			corner: (aTrueTypeFile signedShortAt: offset + 6)
					@ (aTrueTypeFile signedShortAt: offset + 8)
]

{ #category : 'examples' }
GtPdfwFontExamples >> helloWorldCodes [
	<gtExample>
	| resource |
	resource := self resourceFor: 'Hello, World' in: GtPdfwFonts sansRegular.
	self
		assert: (resource codes collect: 
					[:each |
					
					{each code.
					each glyph.
					each text.
					resource face widthOfGlyph: each glyph.
					each firstCommandIndex}])
		equals: #(#(1 9 'H' 652 2) #(2 32 'e' 496 2) #(3 39 'l' 255 2) #(4 42 'o' 542 2) #(5 1103 ',' 249 2) #(6 1 ' ' 200 2) #(7 24 'W' 786 2) #(8 45 'r' 347 2) #(9 31 'd' 555 2)).
	self assert: (resource
				codesOf: (GtPdfwFonts sansRegular glyphRunFor: 'Hello, World' size: 12)
				commandIndex: 3)
		equals: #(1 2 3 3 4 5 6 7 4 8 3 9).
	self
		assert: (resource codes allSatisfy: [:each | each firstCommandIndex = 2]).
	^resource
]

{ #category : 'examples' }
GtPdfwFontExamples >> helloWorldGlyphRun [
	<gtExample>
	| run |
	run := GtPdfwFonts sansRegular glyphRunFor: 'Hello, World' size: 12.
	self assert: run glyphs equals: #(9 32 39 39 42 1103 1 24 42 45 39 31).
	self assert: run texts
		equals: ('Hello, World' asArray collect: [:each | String with: each]).
	self assert: run width equals: 61608 / 1000.
	self assert: run ascent equals: 984 * 12 / 1000.
	self assert: run descent equals: -273 * 12 / 1000.
	self assert: (run entries allSatisfy: [:each | each adjustment = 0]).
	^run
]

{ #category : 'examples' }
GtPdfwFontExamples >> helloWorldGlyphRuns [
	<gtExample>
	| runs |
	runs := self sixFaces
				collect: [:each | each key -> (each value glyphRunFor: 'Hello, World' size: 12)].
	self
		assert: (runs collect: 
					[:each |
					
					{each key.
					each value glyphs.
					each value entries collect: [:entry | entry advance].
					each value width}])
		equals: 
			{
			{'sansRegular'.
			#(9 32 39 39 42 1103 1 24 42 45 39 31).
			#(652 496 255 255 542 249 200 786 542 347 255 555).
			61608 / 1000}.

			{'sansItalic'.
			#(9 32 39 39 42 505 1 24 42 45 39 31).
			#(622 481 248 248 515 242 192 756 515 342 248 535).
			59328 / 1000}.

			{'sansBold'.
			#(9 32 39 39 42 1103 1 24 42 45 39 31).
			#(674 518 286 286 555 300 200 813 555 398 286 573).
			65328 / 1000}.

			{'sansBoldItalic'.
			#(9 32 39 39 42 505 1 24 42 45 39 31).
			#(652 496 275 275 533 291 198 794 533 384 275 546).
			63024 / 1000}.

			{'monoRegular'.
			#(9 32 39 39 42 899 1 24 42 45 39 31).
			Array new: 12 withAll: 600.
			864 / 10}.

			{'monoBold'.
			#(9 32 39 39 42 899 1 24 42 45 39 31).
			Array new: 12 withAll: 600.
			864 / 10}}.
	self
		assert: (runs allSatisfy: [:each | each value missingCharacters isEmpty]).
	self assert: runs first value string equals: 'Hello, World'.
	^runs
]

{ #category : 'examples' }
GtPdfwFontExamples >> helloWorldSubset [
	<gtExample>
	| subset back |
	subset := self subsetFor: 'Hello, World' in: GtPdfwFonts sansRegular.
	self assert: subset glyphs equals: #(0 9 32 39 42 1103 1 24 45 31).
	self assert: subset bytes size equals: 4376.
	self assert: (GtPdfwWrittenFile md5Of: subset bytes)
		equals: 'BAC6B2097770CF0477181F7E1B000D7C'.
	back := subset file.
	self
		assert: (back tableRecords collect: 
					[:each |
					
					{each tag.
					each checksumString.
					each length}])
		equals: #(#('OS/2' '5DDDD7A4' 96) #('cvt ' '01220DCA' 42) #('fpgm' '06599C37' 371) #('glyf' '2A4FB8C5' 1464) #('head' '0D10BE96' 54) #('hhea' '0A8405CC' 36) #('hmtx' '127F0228' 40) #('loca' '00001F22' 44) #('maxp' '0229027A' 32) #('name' '0EDDEEB3' 1868) #('post' 'FFB80032' 32) #('prep' '9A63FD87' 86)).
	self assert: (back tableRecords collect: [:each | each offset]) asArray
		equals: (back tableRecords collect: [:each | each offset])
				asSortedCollection asArray.
	self
		assert: ((back tableBytesOf: 'head') unsignedLongAt: 9 bigEndian: true)
		equals: 16r04EA4215.
	self assert: back numberOfGlyphs equals: 10.
	self assert: back indexToLocFormat equals: 1.
	self assert: ((0 to: 9) collect: [:each | back advanceOf: each]) asArray
		equals: #(653 652 496 255 542 249 200 786 347 555).
	self assert: (back hasTable: 'cmap') not.
	self assert: (GtPdfwFontSubset
				checksumOf: (GtPdfwFontSubset padded: subset bytes))
		equals: 16rB1B0AFBA.
	^subset
]

{ #category : 'examples' }
GtPdfwFontExamples >> limitedCoverage [
	"WRITER.md §W7.2: a face limited to some characters treats every other character as missing, although its cmap maps it; with a substitute policy those become spaces that keep their text; a substitute outside the coverage gives .notdef and a problem, even when the policy records none; the coverage keeps its own copy of the characters"
	<gtExample>
	| sans characters face run spaced substituted unshown |
	sans := GtPdfwFonts sansRegular.
	characters := Set withAll: 'Helo '.
	face := sans withCoverage: (GtPdfwLimitedCoverage characters: characters).
	characters add: $W.
	self assert: (face glyphOf: $H) equals: (sans glyphOf: $H).
	self assert: (face glyphOf: $,) equals: 0.
	self assert: (sans glyphOf: $,) ~= 0.
	self assert: (face glyphOf: $W) equals: 0.
	run := face glyphRunFor: 'Hello, World' size: 12.
	self assert: run missingCharacters asArray equals: #($, $W $r $d).
	self assert: run glyphs asArray
		equals: ('Hello, World' asArray
				collect: [:each | ('Helo ' includes: each) ifTrue: [sans glyphOf: each] ifFalse: [0]]).
	self assert: (face widthOfCharacter: $W) equals: (sans widthOfGlyph: 0).
	spaced := face withMissingGlyphPolicy: (GtPdfwSubstituteForMissingGlyphs
						character: Character space
						zeroAdvance: false
						originalText: true
						recordsProblem: true).
	substituted := spaced glyphRunFor: 'W' size: 12.
	self assert: substituted glyphs asArray
		equals: {sans glyphOf: Character space}.
	self assert: substituted entries first text equals: 'W'.
	self assert: substituted missingCharacters asArray equals: #($W).
	unshown := (face withMissingGlyphPolicy: (GtPdfwSubstituteForMissingGlyphs
						character: $?
						zeroAdvance: true
						originalText: false
						recordsProblem: false))
				glyphRunFor: 'W'
				size: 12.
	self assert: unshown glyphs asArray equals: #(0).
	self assert: unshown entries first text equals: 'W'.
	self assert: unshown entries first advance equals: (sans advanceOf: 0).
	self assert: unshown missingCharacters asArray equals: #($W).
	^run
]

{ #category : 'examples' }
GtPdfwFontExamples >> missingTablesAreNamed [
	<gtExample>
	| error |
	error := self unsupportedFontErrorOf: #[0 1 0 0 0 0 0 0 0 0 0 0].
	self assert: error messageText
		equals: 'Missing TrueType tables: head hhea maxp hmtx loca glyf cmap name post'.
	^error
]

{ #category : 'examples' }
GtPdfwFontExamples >> monoItalicFaces [
	"WRITER.md §W11.6: the italic faces of Source Code Pro that highlighted code uses"
	<gtExample>
	| faces |
	faces :=
			{GtPdfwFonts monoItalic.
			GtPdfwFonts monoBoldItalic}.
	self assert: (faces collect: [:each | each postScriptName])
		equals: #('SourceCodePro-It' 'SourceCodePro-BoldIt').
	^faces
]

{ #category : 'examples' }
GtPdfwFontExamples >> mutoolPlacesGlyphsWhereTheRunDoes [
	"WRITER.md §W7.2: with whole-thousandth widths MuPDF, which rounds widths, places every glyph of a run of a 2048-units face where the run's advances put it; answers the glyphs mutool placed, or without mutool, after checks 1-4, a sentence that says so"
	<gtExample>
	| run script execution backend glyphs expected |
	run := self faceWithUnitsPerEm2048 glyphRunFor: 'Hello, World' size: 12.
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: [:page | page glyphRun: run at: 72 @ 700].
	execution := script execution.
	GtPdfwOracle assertedCheckOf: execution.
	backend := GtPdfiMutoolBackend rasterScale: 0.
	backend isAvailable ifFalse: [^'not run: mutool is not available'].
	glyphs := (GtPdfiDocument
				bytes: execution bytes
				name: 'whole thousandths'
				backend: backend) pages
				first pageDump
				events flatCollect: [:each | each glyphs].
	self assert: glyphs size equals: run entries size.
	expected := 72.
	glyphs with: run entries
		do: 
			[:glyph :entry |
			self assert: (glyph origin x - expected) abs < (1 / 1000).
			expected := expected + (run pointsOf: entry advance)].
	^glyphs
]

{ #category : 'examples' }
GtPdfwFontExamples >> nearestWeights [
	<gtExample>
	| weights |
	weights := #(100 250 500 650 800 1000) collect: 
					[:each |
					each
						-> (GtPdfwFonts face: 'Source Sans Pro' weight: each italic: false) weight].
	self assert: (weights collect: [:each | each value]) asArray
		equals: #(200 200 400 600 700 900).
	self
		assert: (GtPdfwFonts face: 'Source Code Pro' weight: 700 italic: true)
				postScriptName
		equals: 'SourceCodePro-BoldIt'.
	^weights
]

{ #category : 'examples' }
GtPdfwFontExamples >> noPointMatchedComposites [
	<gtExample>
	| counts |
	counts := self sixFaces collect: 
					[:each |
					| file |
					file := each value file.
					each key -> ((0 to: file numberOfGlyphs - 1) inject: 0
								into: 
									[:sum :glyph |
									sum
										+ ((file componentsOf: glyph)
												reject: [:component | component isPositionedByOffsets]) size])].
	self assert: (counts allSatisfy: [:each | each value = 0]).
	self assert: ((GtPdfwFonts sansRegular file componentsOf: 58)
				allSatisfy: [:each | each isPositionedByOffsets]).
	^counts
]

{ #category : 'examples' }
GtPdfwFontExamples >> notdefWithoutText [
	"WRITER.md §W7.3: a character without a glyph shown as .notdef and left out of the text: no ToUnicode entry for its code, still a problem"
	<gtExample>
	| missing face run script execution |
	missing := String with: (Character value: 16r4E2D).
	face := GtPdfwFonts sansRegular
				withMissingGlyphPolicy: GtPdfwNotdefForMissingGlyphs withoutText.
	run := face glyphRunFor: 'a' , missing , 'b' size: 12.
	self assert: run glyphs asArray
		equals: 
			{face glyphOf: $a.
			0.
			face glyphOf: $b}.
	self assert: run entries second text equals: ''.
	self assert: run entries second advance equals: (face advanceOf: 0).
	self assert: run missingCharacters asArray equals: {missing first}.
	self
		assert: ((self resourceFor: 'a' , missing , 'b' in: face) toUnicodeText
				lines copyFrom: 10 to: 13)
				asArray
		equals: #('2 beginbfchar' '<0001> <0061>' '<0003> <0062>' 'endbfchar').
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: [:page | page glyphRun: run at: 72 @ 700].
	execution := script execution.
	self assert: execution problems size equals: 1.
	GtPdfwOracle assertedCheckOf: execution.
	self assert: GtPdfwNotdefForMissingGlyphs withoutText printString
		equals: '.notdef, no text'.
	^run
]

{ #category : 'examples' }
GtPdfwFontExamples >> onlySharedFacesAreCached [
	"WRITER.md §W11.7: the figure cache stores a face by family, weight and style and reads back the shared face; a configured copy would lose its settings, so storing one is an error"
	<gtExample>
	| shared configured |
	shared := GtPdfwFonts sansRegular.
	self assert: (STON fromString: (STON toString: shared)) == shared.
	configured := shared withWidthRule: GtPdfwFloorWidths new.
	GtPdfwValueExamples new writerErrorOf: [STON toString: configured]
		equals: 'Only the shared faces of GtPdfwFonts can be cached, not a configured or unshared SourceSansPro-Regular'.
	^shared
]

{ #category : 'examples' }
GtPdfwFontExamples >> outlineOfAdieresis [
	<gtExample>
	| file outline components |
	file := GtPdfwFonts sansRegular file.
	outline := file outlineOf: 58.
	components := file componentsOf: 58.
	self assert: outline contours size
		equals: (components inject: 0
				into: [:sum :each | sum + (file outlineOf: each glyphIndex) contours size]).
	self assert: outline bounds equals: (self headerBoxOf: 58 in: file).
	self assert: outline bounds equals: (3 @ 0 corner: 541 @ 813).
	self assert: outline contours last start
		equals: (file outlineOf: components last glyphIndex) contours last start
				+ components last offset.
	^outline
]

{ #category : 'examples' }
GtPdfwFontExamples >> outlineOfO [
	<gtExample>
	| file glyph outline |
	file := GtPdfwFonts sansRegular file.
	glyph := file glyphOf: $o.
	outline := file outlineOf: glyph.
	self assert: outline contours size equals: 2.
	self
		assert: (outline contours allSatisfy: [:each | each segments notEmpty]).
	self assert: (outline contours
				anySatisfy: [:each | each segments anySatisfy: [:segment | segment points size = 2]]).
	self assert: outline bounds equals: (self headerBoxOf: glyph in: file).
	self assert: (outline contours
				allSatisfy: [:each | each segments last end = each start]).
	^outline
]

{ #category : 'support' }
GtPdfwFontExamples >> resourceFor: aString in: aFace [
	| resource |
	resource := GtPdfwFontResource
				face: aFace
				name: 'F1'
				references: ((5 to: 9) collect: [:each | GtPdfwReference number: each]).
	resource codesOf: (aFace glyphRunFor: aString size: 12) commandIndex: 2.
	^resource
]

{ #category : 'examples' }
GtPdfwFontExamples >> restrictedEmbedding [
	<gtExample>
	| bytes error |
	bytes := GtPdfwFonts sansRegular file bytes copy.
	bytes
		unsignedShortAt: (GtPdfwFonts sansRegular file offsetOf: 'OS/2') + 8 + 1
		put: 2
		bigEndian: true.
	error := self unsupportedFontErrorOf: bytes.
	self assert: error messageText
		equals: 'Restricted embedding: OS/2 fsType 2'.
	^error
]

{ #category : 'examples' }
GtPdfwFontExamples >> sansRegularFace [
	<gtExample>
	| face |
	face := GtPdfwFonts sansRegular.
	self assert: (self factsOf: face)
		equals: #('SourceSansPro-Regular' 1896 1000 984 -273 0 660 0 false 0 400 '(3,10) format 12' #(-454 -292 2159 968)).
	self assert: face familyName equals: 'Source Sans Pro'.
	self assert: face weight equals: 400.
	self assert: face isItalic not.
	self assert: GtPdfwFonts sansRegular == face.
	^face
]

{ #category : 'support' }
GtPdfwFontExamples >> sixFaces [
	"EXPECTED-FACTS W3.1: the six faces whose facts are given"
	^
	{'sansRegular' -> GtPdfwFonts sansRegular.
	'sansItalic' -> GtPdfwFonts sansItalic.
	'sansBold' -> GtPdfwFonts sansBold.
	'sansBoldItalic' -> GtPdfwFonts sansBoldItalic.
	'monoRegular' -> GtPdfwFonts monoRegular.
	'monoBold' -> GtPdfwFonts monoBold}
]

{ #category : 'support' }
GtPdfwFontExamples >> subsetFor: aString in: aFace [
	^GtPdfwFontSubset face: aFace
		codeGlyphs: ((self resourceFor: aString in: aFace) codes
				collect: [:each | each glyph])
]

{ #category : 'examples' }
GtPdfwFontExamples >> subsetIsNotAFullFont [
	<gtExample>
	| error |
	error := self unsupportedFontErrorOf: self helloWorldSubset bytes.
	self assert: error messageText equals: 'Missing TrueType tables: cmap'.
	^error
]

{ #category : 'examples' }
GtPdfwFontExamples >> subsetOfAAndAdieresis [
	<gtExample>
	| resource subset |
	resource := self
				resourceFor: 'A' , (String with: (Character value: 16rC4))
				in: GtPdfwFonts sansRegular.
	self
		assert: (resource codes collect: 
					[:each |
					
					{each code.
					each glyph}])
		equals: #(#(1 2) #(2 58)).
	subset := GtPdfwFontSubset face: resource face codeGlyphs: #(2 58).
	self assert: subset glyphs equals: #(0 2 58 1800).
	self
		assert: ((subset file componentsOf: 2) collect: [:each | each glyphIndex])
		equals: #(1 3).
	self assert: subset bytes size equals: 3356.
	self assert: (GtPdfwWrittenFile md5Of: subset bytes)
		equals: '91E6A82DF6F454EAE5A435554CD15D21'.
	^subset
]

{ #category : 'examples' }
GtPdfwFontExamples >> subsetTags [
	<gtExample>
	| resource |
	resource := self resourceFor: 'Hello, World' in: GtPdfwFonts sansRegular.
	self assert: (GtPdfwWrittenFile md5Of: resource subsetTagInput)
		equals: '7D530E5602AA4517478DBC5C31DFDB4E'.
	self assert: resource subsetTag equals: 'VFOICO'.
	self
		assert: (self resourceFor: 'Hello' in: GtPdfwFonts sansRegular) subsetTag
		equals: 'WNGJYT'.
	^resource
]

{ #category : 'examples' }
GtPdfwFontExamples >> substituteSpaceForMissingGlyphs [
	"WRITER.md §W7.3: a face whose missing-glyph policy shows a character it cannot map as a space: zero advance in the layout, a space for text extraction, no problem; the cached face keeps .notdef. A policy with the other settings keeps the space's advance and the original text, and records the problem"
	<gtExample>
	| missing face run script execution keeping kept |
	missing := String with: (Character value: 16r4E2D).
	face := GtPdfwFonts sansRegular
				withMissingGlyphPolicy: (GtPdfwSubstituteForMissingGlyphs
						character: Character space
						zeroAdvance: true
						originalText: false
						recordsProblem: false).
	self assert: face ~~ GtPdfwFonts sansRegular.
	self assert: face file == GtPdfwFonts sansRegular file.
	self
		assert: (GtPdfwFonts sansRegular glyphRunFor: missing size: 12) glyphs
		equals: #(0).
	run := face glyphRunFor: 'a' , missing , 'b' size: 12.
	self assert: run glyphs
		equals: 
			{face glyphOf: $a.
			face glyphOf: Character space.
			face glyphOf: $b}.
	self assert: run entries second text equals: ' '.
	self assert: run entries second advance equals: 0.
	self assert: run missingCharacters isEmpty.
	self assert: run width
		equals: (GtPdfwFonts sansRegular glyphRunFor: 'ab' size: 12) width.
	self assert: (face widthOfCharacter: missing first) equals: 0.
	self
		assert: ((self resourceFor: 'a' , missing , 'b' in: face) toUnicodeText
				lines copyFrom: 10 to: 14)
				asArray
		equals: #('3 beginbfchar' '<0001> <0061>' '<0002> <0020>' '<0003> <0062>' 'endbfchar').
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: [:page | page glyphRun: run at: 72 @ 700].
	execution := script execution.
	self assert: execution problems isEmpty.
	GtPdfwOracle assertedCheckOf: execution.
	keeping := GtPdfwFonts sansRegular
				withMissingGlyphPolicy: (GtPdfwSubstituteForMissingGlyphs
						character: Character space
						zeroAdvance: false
						originalText: true
						recordsProblem: true).
	kept := keeping glyphRunFor: missing size: 12.
	self assert: kept entries first text equals: missing.
	self assert: kept entries first advance
		equals: (keeping advanceOf: (keeping glyphOf: Character space)).
	self assert: kept missingCharacters equals: {missing first}.
	self assert: ((self resourceFor: missing in: keeping) toUnicodeText lines
				includes: '<0001> <4E2D>').
	^run
]

{ #category : 'examples' }
GtPdfwFontExamples >> toUnicodeInBlocksOfHundred [
	<gtExample>
	| resource text |
	resource := self resourceFor: ((16r4E00 to: 16r4E00 + 149)
						collect: [:each | Character value: each]
						as: String)
				in: GtPdfwFonts sansRegular.
	text := resource toUnicodeText.
	self assert: resource codeCount equals: 150.
	self assert: (text lines select: [:each | each endsWith: 'beginbfchar'])
		equals: #('100 beginbfchar' '50 beginbfchar').
	self assert: (text lines includes: '<0096> <4E95>').
	^resource
]

{ #category : 'examples' }
GtPdfwFontExamples >> toUnicodeOfHello [
	<gtExample>
	| resource text |
	resource := self resourceFor: 'Hello' in: GtPdfwFonts sansRegular.
	text := resource toUnicodeText.
	self assert: text
		equals: (String lf
				join: #('/CIDInit /ProcSet findresource begin' '12 dict begin' 'begincmap' '/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def' '/CMapName /Adobe-Identity-UCS def' '/CMapType 2 def' '1 begincodespacerange' '<0000> <FFFF>' 'endcodespacerange' '4 beginbfchar' '<0001> <0048>' '<0002> <0065>' '<0003> <006C>' '<0004> <006F>' 'endbfchar' 'endcmap' 'CMapName currentdict /CIDResource defineresource pop' 'end' 'end' '')).
	self assert: text size equals: 387.
	self assert: (GtPdfwWrittenFile md5Of: text asByteArray)
		equals: '143A53AE76A6138C40EE2DCC103598B0'.
	^resource
]

{ #category : 'examples' }
GtPdfwFontExamples >> type1File [
	<gtExample>
	| error |
	error := self unsupportedFontErrorOf: '%!PS-AdobeFont-1.0' asByteArray.
	self assert: error messageText
		equals: 'Not a TrueType file: sfnt version 25215053'.
	^error
]

{ #category : 'examples' }
GtPdfwFontExamples >> unmappedCharacter [
	<gtExample>
	| face run |
	face := GtPdfwFonts sansRegular.
	self assert: (face glyphOf: $H) equals: 9.
	self assert: (face textOfGlyph: 9) equals: 'H'.
	self assert: (face textOfGlyph: 0) equals: ''.
	run := face glyphRunFor: 'a' , (String with: (Character value: 16r4E2D))
				size: 12.
	self assert: run glyphs
		equals: 
			{face glyphOf: $a.
			0}.
	self assert: run glyphs first > 0.
	self assert: run missingCharacters equals: {Character value: 16r4E2D}.
	self assert: run entries last text
		equals: (String with: (Character value: 16r4E2D)).
	self assert: run entries last advance equals: 653.
	^run
]

{ #category : 'support' }
GtPdfwFontExamples >> unsupportedFontErrorOf: aByteArray [
	^self errorOf: [GtPdfwTrueTypeFile bytes: aByteArray]
]

{ #category : 'examples' }
GtPdfwFontExamples >> wholeThousandthsOfAFaceWithUnitsPerEm2048 [
	"WRITER.md §W7.2, §W7.3, §W7.5 (facts: Whole thousandths): widths, run width and descriptor metrics in whole thousandths, rounded half up"
	<gtExample>
	| face run dictionary |
	face := self faceWithUnitsPerEm2048.
	run := face glyphRunFor: 'Hello, World' size: 12.
	self
		assert: (run entries collect: [:each | face widthOfGlyph: each glyph])
				asArray
		equals: #(318 242 125 125 265 122 98 384 265 169 125 271).
	self assert: run width equals: 30108 / 1000.
	self assert: face boundingBox asArray equals: #(-222 -143 1054 473).
	self assert: face ascender equals: 480.
	self assert: face descender equals: -133.
	self assert: face capHeight equals: 322.
	dictionary := (self resourceFor: 'Hello, World' in: face)
				cidFontDictionaryNamed: 'TAG+SourceSansPro-Regular'.
	self assert: (dictionary at: 'DW') pdfBytes asString equals: '319'.
	self assert: (dictionary at: 'W') pdfBytes asString
		equals: '[1 [318 242 125 265 122 98 384 169 271]]'.
	^run
]
