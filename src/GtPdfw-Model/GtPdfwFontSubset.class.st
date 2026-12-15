"
I am the TrueType subset of a font resource: the glyphs of its codes and their components, written as the tables WRITER.md §W7.6 lists.
"
Class {
	#name : 'GtPdfwFontSubset',
	#superclass : 'Object',
	#instVars : [
		'face',
		'glyphs',
		'bytes'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwFontSubset class >> checksumOf: aByteArray [
	"OpenType: the sum of the big-endian 32-bit words, modulo 2^32, over data padded to 4 bytes"
	| sum |
	sum := 0.
	1 to: aByteArray size
		by: 4
		do: [:index | sum := sum + (aByteArray unsignedLongAt: index bigEndian: true)].
	^sum \\ 16r100000000
]

{ #category : 'glyphs' }
GtPdfwFontSubset class >> closedGlyphsOf: anArray in: aTrueTypeFile [
	"WRITER.md §W7.6: glyph 0, the glyph of each code, then the components not yet present, scanning from index 1 and including the glyphs appended while scanning. numGlyphs is 16 bits (OpenType maxp), so a subset holds at most 65,535 glyphs"
	| glyphs present index |
	glyphs := OrderedCollection with: 0.
	glyphs addAll: anArray.
	present := glyphs asSet.
	index := 2.
	[index <= glyphs size] whileTrue: 
			[(aTrueTypeFile componentsOf: (glyphs at: index)) do: 
					[:each |
					(present includes: each glyphIndex)
						ifFalse: 
							[glyphs add: each glyphIndex.
							present add: each glyphIndex]].
			index := index + 1].
	glyphs size > 65535
		ifTrue: 
			[GtPdfwWriterError signal: 'A font subset of ' , glyphs size printString
						, ' glyphs is larger than the 65535 glyphs a font can hold'].
	^glyphs asArray
]

{ #category : 'instance creation' }
GtPdfwFontSubset class >> face: aFace codeGlyphs: anArray [
	^self new setFace: aFace
		glyphs: (self closedGlyphsOf: anArray in: aFace file)
]

{ #category : 'writing' }
GtPdfwFontSubset class >> padded: aByteArray [
	^aByteArray , (ByteArray new: (4 - (aByteArray size \\ 4)) \\ 4)
]

{ #category : 'writing' }
GtPdfwFontSubset class >> tag: aString precedesOrEquals: anotherString [
	"WRITER.md §W7.6: table records sorted by tag, compared by code point"
	1 to: (aString size min: anotherString size)
		do: 
			[:index |
			(aString at: index) asInteger = (anotherString at: index) asInteger
				ifFalse: 
					[^(aString at: index) asInteger < (anotherString at: index) asInteger]].
	^aString size <= anotherString size
]

{ #category : 'writing' }
GtPdfwFontSubset >> assemble: anArrayOfTables [
	"WRITER.md §W7.6, OpenType: searchRange, entrySelector and rangeShift from the table count; every table padded to 4 bytes; checkSumAdjustment = 16rB1B0AFBA - the sum of the file"
	| entrySelector searchRange offset headOffset records body font |
	entrySelector := anArrayOfTables size highBit - 1.
	searchRange := (1 bitShift: entrySelector) * 16.
	offset := 12 + (16 * anArrayOfTables size).
	headOffset := 0.
	records := WriteStream on: (ByteArray new: 16 * anArrayOfTables size).
	body := WriteStream on: (ByteArray new: 4096).
	anArrayOfTables do: 
			[:each |
			| padded |
			padded := self class padded: each value.
			each key = 'head' ifTrue: [headOffset := offset].
			records nextPutAll: each key asByteArray.
			self putLong: (self class checksumOf: padded) on: records.
			self putLong: offset on: records.
			self putLong: each value size on: records.
			body nextPutAll: padded.
			offset := offset + padded size].
	font := (ByteArray streamContents: 
					[:aStream |
					self putLong: 16r00010000 on: aStream.
					self putShort: anArrayOfTables size on: aStream.
					self putShort: searchRange on: aStream.
					self putShort: entrySelector on: aStream.
					self putShort: 16 * anArrayOfTables size - searchRange on: aStream])
				, records contents , body contents.
	font
		unsignedLongAt: headOffset + 9
		put: (16rB1B0AFBA - (self class checksumOf: font)) \\ 16r100000000
		bigEndian: true.
	^font
]

{ #category : 'accessing' }
GtPdfwFontSubset >> bytes [
	^bytes
]

{ #category : 'tables' }
GtPdfwFontSubset >> copyOf: aTag withShort: anInteger at: anOffset [
	| table |
	table := (face file tableBytesOf: aTag) copy.
	table
		unsignedShortAt: anOffset + 1
		put: anInteger
		bigEndian: true.
	^table
]

{ #category : 'accessing' }
GtPdfwFontSubset >> face [
	^face
]

{ #category : 'accessing' }
GtPdfwFontSubset >> file [
	^GtPdfwTrueTypeFile subsetBytes: bytes
]

{ #category : 'tables' }
GtPdfwFontSubset >> glyphData [
	"WRITER.md §W7.6: component indexes inside copied composite glyphs are rewritten to the new indexes"
	| original indexes |
	original := face file.
	indexes := self newIndexes.
	^glyphs collect: 
			[:each |
			| data |
			data := (original glyphBytesOf: each) copy.
			(original componentsOf: each) do: 
					[:component |
					data
						unsignedShortAt: component indexOffset + 1
						put: (indexes at: component glyphIndex)
						bigEndian: true].
			data]
]

{ #category : 'accessing' }
GtPdfwFontSubset >> glyphs [
	^glyphs
]

{ #category : 'views' }
GtPdfwFontSubset >> gtGlyphMappingFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Glyph mapping';
		question: 'Which glyph of the original face is each glyph of the subset?';
		priority: 20;
		items: [(1 to: glyphs size) asArray];
		column: 'Subset glyph'
			text: [:each | each - 1]
			width: 100;
		column: 'Original glyph'
			text: [:each | glyphs at: each]
			width: 100;
		column: 'Text'
			text: [:each | GtPdfwDescriptionText quoted: (face textOfGlyph: (glyphs at: each))];
		send: [:each | face outlineOf: (glyphs at: each)]
]

{ #category : 'views' }
GtPdfwFontSubset >> gtTablesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Tables';
		question: 'Which tables, with which sizes, does this subset have?';
		priority: 10;
		object: [self file];
		view: #gtTablesFor:
]

{ #category : 'tables' }
GtPdfwFontSubset >> head [
	"WRITER.md §W7.6: indexToLocFormat 1; checkSumAdjustment is 0 until the whole file is summed"
	| head |
	head := (face file tableBytesOf: 'head') copy.
	head unsignedLongAt: 9 put: 0 bigEndian: true.
	head unsignedShortAt: 51 put: 1 bigEndian: true.
	^head
]

{ #category : 'tables' }
GtPdfwFontSubset >> horizontalMetrics [
	"WRITER.md §W7.6: a full pair (advance, left side bearing) per glyph"
	| original |
	original := face file.
	^ByteArray streamContents: 
			[:aStream |
			glyphs do: 
					[:each |
					self putShort: (original advanceOf: each) on: aStream.
					self putShort: ((original leftSideBearingOf: each) bitAnd: 16rFFFF)
						on: aStream]]
]

{ #category : 'tables' }
GtPdfwFontSubset >> locaOf: aCollectionOfGlyphData [
	"WRITER.md §W7.6: long offsets, numGlyphs + 1 entries, no padding between glyphs"
	| offset |
	offset := 0.
	^ByteArray streamContents: 
			[:aStream |
			self putLong: 0 on: aStream.
			aCollectionOfGlyphData do: 
					[:each |
					offset := offset + each size.
					self putLong: offset on: aStream]]
]

{ #category : 'tables' }
GtPdfwFontSubset >> newIndexes [
	"WRITER.md §W7.6: a component that is the glyph of several codes uses the lowest index"
	| indexes |
	indexes := Dictionary new.
	glyphs
		doWithIndex: [:each :index | indexes at: each ifAbsentPut: [index - 1]].
	^indexes
]

{ #category : 'tables' }
GtPdfwFontSubset >> post [
	"WRITER.md §W7.6: the original 32-byte header with version 3.0, no glyph names"
	| post |
	post := (face file tableBytesOf: 'post') copyFrom: 1 to: 32.
	post unsignedLongAt: 1 put: 16r00030000 bigEndian: true.
	^post
]

{ #category : 'printing' }
GtPdfwFontSubset >> printOn: aStream [
	aStream
		nextPutAll: 'subset of ';
		nextPutAll: face postScriptName;
		nextPutAll: ', ';
		print: glyphs size;
		nextPutAll: ' glyphs, ';
		print: bytes size;
		nextPutAll: ' bytes'
]

{ #category : 'writing' }
GtPdfwFontSubset >> putLong: anInteger on: aStream [
	self putShort: (anInteger bitShift: -16) on: aStream.
	self putShort: (anInteger bitAnd: 16rFFFF) on: aStream
]

{ #category : 'writing' }
GtPdfwFontSubset >> putShort: anInteger on: aStream [
	aStream
		nextPut: (anInteger bitShift: -8);
		nextPut: (anInteger bitAnd: 16rFF)
]

{ #category : 'initialization' }
GtPdfwFontSubset >> setFace: aFace glyphs: anArray [
	face := aFace.
	glyphs := anArray.
	bytes := self assemble: self sortedTables
]

{ #category : 'tables' }
GtPdfwFontSubset >> sortedTables [
	^(self tables
		asSortedCollection: [:first :second | self class tag: first key precedesOrEquals: second key])
			asArray
]

{ #category : 'tables' }
GtPdfwFontSubset >> tables [
	"WRITER.md §W7.6: the tables of the subset, before sorting"
	| original data tables |
	original := face file.
	data := self glyphData.
	tables := OrderedCollection new.
	tables
		add: 'glyf' -> (ByteArray
						streamContents: [:aStream | data do: [:each | aStream nextPutAll: each]]).
	tables add: 'loca' -> (self locaOf: data).
	tables add: 'head' -> self head.
	tables
		add: 'hhea' -> (self
						copyOf: 'hhea'
						withShort: glyphs size
						at: 34).
	tables add: 'hmtx' -> self horizontalMetrics.
	tables
		add: 'maxp' -> (self
						copyOf: 'maxp'
						withShort: glyphs size
						at: 4).
	tables add: 'post' -> self post.
	#('name' 'OS/2' 'cvt ' 'fpgm' 'prep') do: 
			[:each |
			(original hasTable: each)
				ifTrue: [tables add: each -> (original tableBytesOf: each)]].
	^tables
]
