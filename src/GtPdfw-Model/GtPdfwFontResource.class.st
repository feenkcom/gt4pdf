"
I am the font resource of one face in a document: its resource name, the references of its five objects, and its codes in first-use order. At finish I write the Type0 font, the CIDFont, the descriptor, the subset and the ToUnicode CMap.
"
Class {
	#name : 'GtPdfwFontResource',
	#superclass : 'Object',
	#instVars : [
		'face',
		'name',
		'references',
		'codes',
		'codeIndex',
		'subset'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFontResource class >> face: aFace name: aString references: anArray [
	^self new setFace: aFace name: aString references: anArray
]

{ #category : 'accessing' }
GtPdfwFontResource class >> toUnicodeFooter [
	^#('endcmap' 'CMapName currentdict /CIDResource defineresource pop' 'end' 'end')
]

{ #category : 'accessing' }
GtPdfwFontResource class >> toUnicodeHeader [
	^#('/CIDInit /ProcSet findresource begin' '12 dict begin' 'begincmap' '/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def' '/CMapName /Adobe-Identity-UCS def' '/CMapType 2 def' '1 begincodespacerange' '<0000> <FFFF>' 'endcodespacerange')
]

{ #category : 'codes' }
GtPdfwFontResource >> addCodeForGlyph: aGlyph text: aString commandIndex: anInteger [
	"WRITER.md §W7.4: with .notdef a font holds at most 65,535 glyphs, so a resource has at most 65,534 codes"
	| code |
	codes size >= 65534
		ifTrue: 
			[GtPdfwWriterError
				signal: 'More than 65534 codes in the font resource ' , name , ' of '
						, face postScriptName].
	code := GtPdfwFontCode
				code: codes size + 1
				glyph: aGlyph
				text: aString
				firstCommandIndex: anInteger.
	codes add: code.
	codeIndex at: 
			{aGlyph.
			aString}
		put: code code.
	^code code
]

{ #category : 'writing' }
GtPdfwFontResource >> cidFontDictionaryNamed: aBaseFontName [
	"WRITER.md §W7.5: code i shows glyph i of the subset (CIDToGIDMap /Identity); /W gives the widths of codes 1 to n, in whole thousandths"
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'Font');
		at: 'Subtype' put: (GtPdfwName named: 'CIDFontType2');
		at: 'BaseFont' put: (GtPdfwName named: aBaseFontName);
		at: 'CIDSystemInfo' put: self cidSystemInfo;
		at: 'FontDescriptor' put: self descriptorReference;
		at: 'DW' put: (GtPdfwInteger value: (face widthOfGlyph: 0));
		at: 'W'
			put: (GtPdfwArray withAll: 
						{GtPdfwInteger value: 1.
						GtPdfwArray withAll: (codes
									collect: [:each | GtPdfwInteger value: (face widthOfGlyph: each glyph)])});
		at: 'CIDToGIDMap' put: (GtPdfwName named: 'Identity');
		yourself
]

{ #category : 'accessing' }
GtPdfwFontResource >> cidFontReference [
	^references second
]

{ #category : 'writing' }
GtPdfwFontResource >> cidSystemInfo [
	^(GtPdfwDictionary new)
		at: 'Registry' put: (GtPdfwLiteralString bytes: 'Adobe' asByteArray);
		at: 'Ordering' put: (GtPdfwLiteralString bytes: 'Identity' asByteArray);
		at: 'Supplement' put: (GtPdfwInteger value: 0);
		yourself
]

{ #category : 'accessing' }
GtPdfwFontResource >> codeCount [
	^codes size
]

{ #category : 'codes' }
GtPdfwFontResource >> codeOfGlyph: aGlyph text: aString commandIndex: anInteger [
	"WRITER.md §W7.4: one code per distinct (glyph, text) pair, in first-use order from 1"
	^codeIndex at: 
			{aGlyph.
			aString}
		ifAbsent: [self addCodeForGlyph: aGlyph text: aString commandIndex: anInteger]
]

{ #category : 'accessing' }
GtPdfwFontResource >> codes [
	^codes asArray
]

{ #category : 'codes' }
GtPdfwFontResource >> codesOf: aGlyphRun commandIndex: anInteger [
	^aGlyphRun entries collect: 
			[:each |
			self
				codeOfGlyph: each glyph
				text: each text
				commandIndex: anInteger]
]

{ #category : 'writing' }
GtPdfwFontResource >> descriptorFlags [
	"WRITER.md §W7.5, PDF 32000-1 §9.8.2: Nonsymbolic (32), Italic (64), FixedPitch (1)"
	^32 + (face italicAngle = 0 ifTrue: [0] ifFalse: [64])
		+ (face isFixedPitch ifTrue: [1] ifFalse: [0])
]

{ #category : 'writing' }
GtPdfwFontResource >> descriptorNamed: aBaseFontName [
	"WRITER.md §W7.5: the metrics in whole thousandths of an em (§W7.2), the italic angle in degrees"
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'FontDescriptor');
		at: 'FontName' put: (GtPdfwName named: aBaseFontName);
		at: 'Flags' put: (GtPdfwInteger value: self descriptorFlags);
		at: 'FontBBox'
			put: (GtPdfwArray
					withAll: (face boundingBox collect: [:each | GtPdfwInteger value: each]));
		at: 'ItalicAngle' put: (GtPdfwReal value: face italicAngle);
		at: 'Ascent' put: (GtPdfwInteger value: face ascender);
		at: 'Descent' put: (GtPdfwInteger value: face descender);
		at: 'CapHeight' put: (GtPdfwInteger value: face capHeight);
		at: 'StemV' put: (GtPdfwInteger value: 80);
		at: 'FontFile2' put: self fontFileReference;
		yourself
]

{ #category : 'accessing' }
GtPdfwFontResource >> descriptorReference [
	^references third
]

{ #category : 'accessing' }
GtPdfwFontResource >> face [
	^face
]

{ #category : 'accessing' }
GtPdfwFontResource >> fontFileReference [
	^references fourth
]

{ #category : 'writing' }
GtPdfwFontResource >> fontFileStream [
	^GtPdfwStream
		dictionary: ((GtPdfwDictionary new)
				at: 'Length1' put: (GtPdfwInteger value: subset bytes size);
				yourself)
		data: subset bytes
		encoding: GtPdfwFlateEncoding new
]

{ #category : 'views' }
GtPdfwFontResource >> gtCodesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Codes';
		question: 'Which code stands for which glyph and text, with which width, first used by which command?';
		priority: 10;
		items: [codes asArray];
		column: 'Code'
			text: [:each | each code]
			width: 60;
		column: 'Glyph'
			text: [:each | each glyph]
			width: 60;
		column: 'Text'
			text: [:each | GtPdfwDescriptionText quoted: each text]
			width: 80;
		column: 'Width'
			text: [:each | GtPdfwDescriptionText real: (face widthOfGlyph: each glyph)]
			width: 70;
		column: 'First command' text: [:each | each firstCommandIndex]
]

{ #category : 'views' }
GtPdfwFontResource >> gtSubsetFor: aView [
	<gtView>
	^(aView forward)
		title: 'Subset';
		question: 'Which tables, with which sizes, has the font subset written for this resource?';
		priority: 20;
		object: [subset];
		view: #gtTablesFor:
]

{ #category : 'accessing' }
GtPdfwFontResource >> name [
	^name
]

{ #category : 'printing' }
GtPdfwFontResource >> printOn: aStream [
	aStream
		nextPutAll: name;
		space;
		nextPutAll: face postScriptName;
		nextPutAll: ', ';
		print: codes size;
		nextPutAll: ' codes'
]

{ #category : 'accessing' }
GtPdfwFontResource >> references [
	^references
]

{ #category : 'initialization' }
GtPdfwFontResource >> setFace: aFace name: aString references: anArray [
	face := aFace.
	name := aString.
	references := anArray asArray.
	codes := OrderedCollection new.
	codeIndex := Dictionary new.
	subset := GtPdfwNoFontSubset new
]

{ #category : 'accessing' }
GtPdfwFontResource >> subset [
	^subset
]

{ #category : 'writing' }
GtPdfwFontResource >> subsetTag [
	"WRITER.md §W7.5: letter i is $A + (byte i of the MD5 \\ 26)"
	| digest |
	digest := MD5 hashMessage: self subsetTagInput.
	^String withAll: ((1 to: 6)
				collect: [:each | Character value: 65 + ((digest at: each) \\ 26)])
]

{ #category : 'writing' }
GtPdfwFontResource >> subsetTagInput [
	"WRITER.md §W7.5: the PostScript name in UTF-8, then per code its glyph (2 bytes, big-endian), its text in UTF-8 and a 0 byte"
	^ByteArray streamContents: 
			[:aStream |
			aStream nextPutAll: face postScriptName utf8Encoded.
			codes do: 
					[:each |
					aStream
						nextPut: each glyph // 256;
						nextPut: each glyph \\ 256;
						nextPutAll: each text utf8Encoded;
						nextPut: 0]]
]

{ #category : 'accessing' }
GtPdfwFontResource >> toUnicodeReference [
	^references fifth
]

{ #category : 'writing' }
GtPdfwFontResource >> toUnicodeStream [
	^GtPdfwStream
		dictionary: GtPdfwDictionary new
		data: self toUnicodeText asByteArray
		encoding: GtPdfwFlateEncoding new
]

{ #category : 'writing' }
GtPdfwFontResource >> toUnicodeText [
	"WRITER.md §W7.5: one beginbfchar block per 100 codes; code 0 and codes without text are not listed"
	| listed |
	listed := (codes reject: [:each | each text isEmpty]) asArray.
	^String streamContents: 
			[:aStream |
			self class toUnicodeHeader do: 
					[:each |
					aStream
						nextPutAll: each;
						lf].
			(1 to: listed size by: 100) do: 
					[:start |
					| block |
					block := listed copyFrom: start to: (start + 99 min: listed size).
					aStream
						print: block size;
						nextPutAll: ' beginbfchar';
						lf.
					block do: 
							[:each |
							aStream
								nextPut: $<;
								nextPutAll: (GtPdfwValue hexOf: each code digits: 4);
								nextPutAll: '> <';
								nextPutAll: (GtPdfwLiteralString utf16BigEndianOf: each text) hex
											asUppercase;
								nextPut: $>;
								lf].
					aStream
						nextPutAll: 'endbfchar';
						lf].
			self class toUnicodeFooter do: 
					[:each |
					aStream
						nextPutAll: each;
						lf]]
]

{ #category : 'writing' }
GtPdfwFontResource >> type0DictionaryNamed: aBaseFontName [
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'Font');
		at: 'Subtype' put: (GtPdfwName named: 'Type0');
		at: 'BaseFont' put: (GtPdfwName named: aBaseFontName);
		at: 'Encoding' put: (GtPdfwName named: 'Identity-H');
		at: 'DescendantFonts' put: (GtPdfwArray withAll: {self cidFontReference});
		at: 'ToUnicode' put: self toUnicodeReference;
		yourself
]

{ #category : 'accessing' }
GtPdfwFontResource >> type0Reference [
	^references first
]

{ #category : 'writing' }
GtPdfwFontResource >> writeOn: aFileWriter [
	"WRITER.md §W4.5 items 3 and 6: Type0, CIDFont, descriptor, font file and ToUnicode, at finish"
	| baseFont |
	subset := GtPdfwFontSubset face: face
				codeGlyphs: (codes collect: [:each | each glyph]) asArray.
	baseFont := self subsetTag , '+' , face postScriptName.
	aFileWriter
		write: (self type0DictionaryNamed: baseFont)
		as: self type0Reference
		kind: 'Font'.
	aFileWriter
		write: (self cidFontDictionaryNamed: baseFont)
		as: self cidFontReference
		kind: 'CIDFont'.
	aFileWriter
		write: (self descriptorNamed: baseFont)
		as: self descriptorReference
		kind: 'FontDescriptor'.
	aFileWriter
		write: self fontFileStream
		as: self fontFileReference
		kind: 'FontFile'.
	aFileWriter
		write: self toUnicodeStream
		as: self toUnicodeReference
		kind: 'ToUnicode'
]
