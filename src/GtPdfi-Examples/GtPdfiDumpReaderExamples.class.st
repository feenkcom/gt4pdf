"
I hold examples of GtPdfiDumpReader on the stored fixture dumps and on in-memory copies of the f2 dump: the objects, streams, sources, events, glyphs and run record it reads, and the dump format errors it signals for altered or missing files.
"
Class {
	#name : 'GtPdfiDumpReaderExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> acceptsMissingPageFileOfFailedPage [
	<gtExample>
	| source dump |
	source := self f2InMemorySource withoutFile: 'pages/0001.json'.
	source := source withFile: 'run.json'
				bytes: (STONJSON toString: ((self json: 'run.json' in: source)
								at: 'failedPages' put: #(1);
								yourself))
						utf8Encoded.
	dump := GtPdfiDumpReader read: source.
	self assert: dump pages first isFailed.
	self assert: dump runRecord failedPages asArray equals: #(1).
	^dump
]

{ #category : 'support' }
GtPdfiDumpReaderExamples >> dumpOf: aFixtureName [
	^GtPdfiDumpReader read: (GtPdfiFixtures dumpSource: aFixtureName)
]

{ #category : 'support' }
GtPdfiDumpReaderExamples >> errorReading: aSource expectingPath: aPath [
	| error |
	error := 
			[GtPdfiDumpReader read: aSource.
			GtPdfiNoData new]
					on: GtPdfiDumpFormatError
					do: [:signalled | signalled].
	self assert: error class equals: GtPdfiDumpFormatError.
	self assert: error path equals: aPath.
	self assert: error messageText notEmpty.
	^error
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f10DumpImageEvents [
	<gtExample>
	| source events |
	source := (self dumpOf: 'f10-inline-images') pages first sources first.
	self assert: source operatorNames equals: #('q' 'cm' 'Q' 'q' 'rg' 'cm' 'Q').
	events := source events.
	self assert: (events collect: [:each | each factKey]) asArray
		equals: #('image' 'imageMask').
	self assert: events first bbox
		equals: (GtPdfiRect
				left: 20
				top: 140
				right: 60
				bottom: 180).
	self assert: events first width @ events first height equals: 2 @ 2.
	self assert: events second bbox
		equals: (GtPdfiRect
				left: 100
				top: 90
				right: 180
				bottom: 100).
	self assert: events second width @ events second height equals: 8 @ 1.
	^events
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f12DumpCharacterContinuations [
	<gtExample>
	| glyphs continuations |
	glyphs := (self dumpOf: 'f12-ligatures') pages first sources first events
				first glyphs.
	self assert: glyphs size equals: 10.
	self assert: (glyphs collect: [:each | each gid]) asArray
		equals: #(80 71 109 -1 68 70 110 -1 80 88).
	continuations := glyphs select: [:each | each gid < 0].
	self assert: (continuations collect: [:each | each class name]) asArray
		equals: #(#GtPdfiCharacterContinuation #GtPdfiCharacterContinuation).
	self assert: (continuations collect: [:each | each character]) asArray
		equals: #($i $l).
	self assert: (continuations allSatisfy: [:each | each advance = 0]).
	self assert: (continuations first origin x - 30.008) abs < 0.001.
	self assert: continuations first area isEmpty.
	^continuations
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f17DumpDirectAnnotationSource [
	<gtExample>
	| sources |
	sources := (self dumpOf: 'f17-direct-annotations') pages first sources.
	self assert: (sources collect: [:each | each kind]) asArray
		equals: #('pageContents' 'annotation').
	self assert: sources first annotsIndex equals: GtPdfiNoData new.
	self assert: sources second objectNum equals: 0.
	self assert: sources second annotsIndex equals: 1.
	self assert: sources second annotationType equals: 'Square'.
	self assert: sources second appearanceObjectNum number equals: 7.
	^sources second
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f1Dump [
	<gtExample>
	| dump stream |
	dump := self dumpOf: 'f1-minimal'.
	self assert: dump pageCount equals: 1.
	self assert: dump repaired not.
	self assert: dump objectCount equals: 5.
	self assert: dump table numbers asArray equals: #(1 2 3 4).
	stream := (dump table resolve: 4) value.
	self assert: stream isStream.
	self assert: stream raw size equals: 0.
	self assert: stream decoded size equals: 0.
	self assert: dump pages first sources first events isEmpty.
	^dump
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f2Dump [
	<gtExample>
	| dump page events glyphs |
	dump := self dumpOf: 'f2-shapes-and-text'.
	self assert: dump repaired not.
	self assert: dump pdfVersion equals: (GtPdfiVersion major: 1 minor: 4).
	page := dump pages first.
	self assert: page objectNum equals: 3.
	self assert: page bounds
		equals: (GtPdfiRect
				left: 0
				top: 0
				right: 200
				bottom: 200).
	self assert: page userToDevice
		equals: (GtPdfiMatrix
				a: 1
				b: 0
				c: 0
				d: -1
				e: 0
				f: 200).
	self assert: page sources size equals: 1.
	self assert: page sources first operatorNames
		equals: #('q' 'rg' 'RG' 'w' 're' 'b' 'Q' 'BT' 'Tf' 'Td' 'Tj' 'ET').
	events := page sources first events.
	self assert: (events collect: [:each | each factKey]) asArray
		equals: #('fillPath' 'strokePath' 'text:fill').
	self assert: events first bbox
		equals: (GtPdfiRect
				left: 20
				top: 130
				right: 120
				bottom: 180).
	self assert: events second bbox equals: events first bbox.
	glyphs := events third glyphs.
	self assert: (glyphs collect: [:each | each character]) asArray
		equals: #($H $i).
	self assert: glyphs first trm
		equals: (GtPdfiMatrix
				a: 12
				b: 0
				c: 0
				d: -12
				e: 20
				f: 50).
	self assert: (glyphs first advance - 0.722) abs < 0.001.
	self assert: (glyphs second origin x - 28.664) abs < 0.001.
	self assert: glyphs second origin y equals: 50.
	self assert: (glyphs second advance - 0.222) abs < 0.001.
	^dump
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f2GlyphArea [
	<gtExample>
	| glyph area |
	glyph := self f2Dump pages first sources first events third glyphs first.
	area := glyph bbox.
	self assert: (area left - 20) abs < 0.001.
	self assert: (area top - 40.4) abs < 0.001.
	self assert: (area right - 28.664) abs < 0.001.
	self assert: (area bottom - 52.4) abs < 0.001.
	^glyph
]

{ #category : 'support' }
GtPdfiDumpReaderExamples >> f2InMemorySource [
	^GtPdfiInMemoryDumpSource
		fromDirectory: (GtPdfiFixtures dumpDirectory: 'f2-shapes-and-text')
]

{ #category : 'support' }
GtPdfiDumpReaderExamples >> f2SourceWith: aName changedBy: aBlock [
	| source json |
	source := self f2InMemorySource.
	json := self json: aName in: source.
	aBlock value: json.
	^source withFile: aName bytes: (STONJSON toString: json) utf8Encoded
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f4DumpRunRecord [
	<gtExample>
	| dump |
	dump := self dumpOf: 'f4-broken-xref-offsets'.
	self assert: dump repaired.
	self assert: dump runRecord invocations size equals: 1.
	self assert: dump runRecord invocations first exitStatus equals: 0.
	self assert: dump runRecord distinctStderrLines
		equals: #('syntax error: expected ''obj'' keyword (6 0 ?)' 'warning: trying to repair broken xref' 'warning: repairing PDF document').
	^dump runRecord
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f5DumpSources [
	<gtExample>
	| sources widget |
	sources := (self dumpOf: 'f5-form-and-widget') pages first sources.
	self assert: (sources collect: [:each | each kind]) asArray
		equals: #('pageContents' 'widget').
	self assert: sources first objectNum equals: 3.
	self assert: sources first operatorNames equals: #('q' 'cm' 'Q').
	self
		assert: (sources first events collect: [:each | each factKey]) asArray
		equals: #('clipPath' 'fillPath' 'marker:popClip').
	widget := sources second.
	self assert: widget objectNum equals: 7.
	self assert: widget annotationType equals: 'Widget'.
	self assert: widget appearanceObjectNum
		equals: (GtPdfiObjectNumber number: 8).
	self assert: widget operatorNames isEmpty.
	self assert: (widget events collect: [:each | each factKey]) asArray
		equals: #('clipPath' 'strokePath' 'text:fill' 'marker:popClip').
	self assert: widget events second bbox
		equals: (GtPdfiRect
				left: 20.5
				top: 160.5
				right: 99.5
				bottom: 179.5).
	self assert: widget events third text equals: 'Ann'.
	self assert: sources first annotationType equals: GtPdfiNoData new.
	self assert: sources first appearanceObjectNum
		equals: GtPdfiNoObjectNumber new.
	^sources
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f6DumpStreams [
	<gtExample>
	| dump |
	dump := self dumpOf: 'f6-object-streams'.
	self assert: dump objectCount equals: 7.
	self
		assert: ((dump table objects select: [:each | each isStream])
				collect: [:each | each number]) asArray
		equals: #(4 5 6).
	self assert: (#(4 5 6)
				collect: [:each | (dump table resolve: each) value decoded size])
		equals: #(25 140 42).
	self assert: dump trailer dictionary keys asArray
		equals: #('Type' 'Size' 'W' 'Root' 'Filter' 'Length').
	^dump
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> f9DumpEmptyStream [
	<gtExample>
	| dump stream |
	dump := self dumpOf: 'f9-predictor-and-filters'.
	self assert: dump repaired not.
	stream := (dump table resolve: 5) value.
	self assert: stream isStream.
	self assert: stream decoded isDecoded.
	self assert: stream decoded size equals: 0.
	self assert: (dump table resolve: 6) value decoded size equals: 42.
	self assert: dump runRecord distinctStderrLines
		equals: #('library error: zlib error: incorrect header check' 'warning: read error; treating as end of file').
	^stream
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> fixtureDumps [
	<gtExample>
	| dumps |
	dumps := GtPdfiFixtures fixtureNames collect: [:each | self dumpOf: each].
	self assert: dumps size equals: 12.
	self assert: (dumps
				allSatisfy: [:each | each backendDescription = 'mutool 1.25.0']).
	self assert: (dumps
				allSatisfy: [:each | each pageCount = 1 and: [each pages size = 1]]).
	self assert: (dumps allSatisfy: [:each | each fileName = 'source.pdf']).
	self
		assert: (dumps allSatisfy: [:each | each runRecord failedPages isEmpty]).
	self
		assert: (dumps allSatisfy: [:each | each pages first raster isPresent not]).
	^dumps
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> inMemoryF2Dump [
	<gtExample>
	| dump |
	dump := GtPdfiDumpReader read: self f2InMemorySource.
	self assert: dump objectCount equals: 6.
	self assert: dump pages first sources first events size equals: 3.
	^dump
]

{ #category : 'support' }
GtPdfiDumpReaderExamples >> json: aName in: aSource [
	^STONJSON fromString: (aSource bytesOf: aName) utf8Decoded
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> laterFixtureDumps [
	<gtExample>
	| dumps |
	dumps := GtPdfiFixtures laterFixtureNames
				collect: [:each | self dumpOf: each].
	self assert: dumps size equals: 12.
	self assert: (dumps
				allSatisfy: [:each | each backendDescription = 'mutool 1.25.0']).
	self assert: (dumps
				allSatisfy: [:each | each pageCount = 1 and: [each pages size = 1]]).
	self
		assert: ((dumps
				reject: [:each | each runRecord distinctStderrLines isEmpty])
					collect: [:each | each runRecord distinctStderrLines size]) asArray
		equals: #(2 1).
	self
		assert: (dumps allSatisfy: [:each | each runRecord failedPages isEmpty]).
	^dumps
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsBboxWithThreeNumbers [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'pages/0001.json'
				changedBy: 
					[:page |
					((page at: 'sources') first at: 'events') first at: 'bbox' put: #(1 2 3)])
		expectingPath: 'pages/0001.json.sources[0].events[0].bbox'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsEventWithUnknownKind [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'pages/0001.json'
				changedBy: 
					[:page |
					((page at: 'sources') first at: 'events') first at: 'kind' put: 'paint'])
		expectingPath: 'pages/0001.json.sources[0].events[0].kind'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsGlyphWithoutAdvance [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'pages/0001.json'
				changedBy: 
					[:page |
					((self textEventIn: page) at: 'glyphs') first removeKey: 'advance'])
		expectingPath: 'pages/0001.json.sources[0].events[2].glyphs[0].advance'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsMissingObjectsFile [
	<gtExample>
	^self errorReading: (self f2InMemorySource withoutFile: 'objects.json')
		expectingPath: 'objects.json'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsMissingPageFile [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'manifest.json'
				changedBy: 
					[:manifest |
					manifest at: 'pages'
						put: ((manifest at: 'pages') copyWith: ((Dictionary new)
										at: 'number' put: 2;
										at: 'file' put: 'pages/0002.json';
										yourself)).
					(manifest at: 'document') at: 'pageCount' put: 2])
		expectingPath: 'manifest.json.pages[1].file'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsMissingTrailer [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'manifest.json'
				changedBy: [:manifest | manifest removeKey: 'trailer'])
		expectingPath: 'manifest.json.trailer'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsPageNumbersNotInOrder [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'manifest.json'
				changedBy: [:manifest | (manifest at: 'pages') first at: 'number' put: 2])
		expectingPath: 'manifest.json.pages[0].number'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsRawStreamLongerThanRawLength [
	<gtExample>
	| source |
	source := self f2InMemorySource.
	^self errorReading: (source withFile: 'streams/4.raw'
				bytes: (source bytesOf: 'streams/4.raw') , #[32])
		expectingPath: 'objects.json.objects[3].stream.rawLength'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsSourceWithoutAppearanceObjectNum [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'pages/0001.json'
				changedBy: [:page | (page at: 'sources') first removeKey: 'appearanceObjectNum'])
		expectingPath: 'pages/0001.json.sources[0].appearanceObjectNum'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsUnexpectedManifestKey [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'manifest.json'
				changedBy: [:manifest | manifest at: 'extra' put: 1])
		expectingPath: 'manifest.json.extra'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsUnknownOperatorName [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'pages/0001.json'
				changedBy: 
					[:page |
					| source |
					source := (page at: 'sources') first.
					source at: 'operatorNames'
						put: ((source at: 'operatorNames') copyWith: 'gs')])
		expectingPath: 'pages/0001.json.sources[0].operatorNames[12]'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsUppercaseHexString [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'objects.json'
				changedBy: 
					[:objects |
					(objects at: 'objects') at: 1
						put: ((Dictionary new)
								at: 'kind' put: 'object';
								at: 'num' put: ((objects at: 'objects') first at: 'num');
								at: 'value'
									put: ((Dictionary new)
											at: 'kind' put: 'string';
											at: 'hex' put: 'AB';
											yourself);
								yourself)])
		expectingPath: 'objects.json.objects[0].value.hex'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsValueWithoutKind [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'objects.json'
				changedBy: [:objects | ((objects at: 'objects') first at: 'value') removeKey: 'kind'])
		expectingPath: 'objects.json.objects[0].value.kind'
]

{ #category : 'examples' }
GtPdfiDumpReaderExamples >> rejectsWrongVersion [
	<gtExample>
	^self errorReading: (self f2SourceWith: 'manifest.json'
				changedBy: [:manifest | manifest at: 'version' put: 2])
		expectingPath: 'manifest.json.version'
]

{ #category : 'support' }
GtPdfiDumpReaderExamples >> textEventIn: aPageJson [
	^((aPageJson at: 'sources') first at: 'events')
		detect: [:each | (each at: 'kind') = 'text']
]
