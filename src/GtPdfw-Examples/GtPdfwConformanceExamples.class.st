"
I show PDF/A-2b documents: the metadata and the output profile they add, the profile itself, and the mode options PDF/A-2 refuses.
"
Class {
	#name : 'GtPdfwConformanceExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'helpers' }
GtPdfwConformanceExamples >> executionOf: aScript in: aWriteMode [
	^(GtPdfwExecution
		inMemorySource: aScript commandSource
		mode: aWriteMode
		recording: GtPdfwRecordAll new)
		run;
		yourself
]

{ #category : 'helpers' }
GtPdfwConformanceExamples >> nest: anInteger groupsIn: aBuilder [
	self
		nest: anInteger
		groupsIn: aBuilder
		drawing: [:builder | builder fillRectangle: (0 @ 0 extent: 10 @ 10)]
]

{ #category : 'helpers' }
GtPdfwConformanceExamples >> nest: anInteger groupsIn: aBuilder drawing: aBlock [
	anInteger = 0 ifTrue: [^aBlock value: aBuilder].
	aBuilder transform: (GtPdfwMatrix translation: 1 @ 1)
		do: 
			[:group |
			self
				nest: anInteger - 1
				groupsIn: group
				drawing: aBlock]
]

{ #category : 'helpers' }
GtPdfwConformanceExamples >> objectOf: aNumber in: anExecution [
	^(GtPdfwNavigationExamples new objectBytesOf: aNumber in: anExecution)
		lines
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bDocumentOracle [
	"Checks 1-4 on the readable PDF/A-2b document"
	<gtExample>
	^GtPdfwOracle
		assertedCheckOf: (self executionOf: self pdfA2bDocumentScript
				in: self pdfA2bMode)
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bDocumentScript [
	"Every kind of content GtPdfw writes in one document: shapes with alpha, a clip and a dash, text, an image with a soft mask, a JPEG, a URI link, a destination, an outline, page labels and information"
	<gtExample>
	| script |
	script := GtPdfwDrawingExamples new shapesScript.
	script title: 'Every kind of content'.
	script pageLabel: GtPdfwLowerRomanLabel new.
	script outline: 'Shapes' level: 1 destination: 'start'.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page
				font: GtPdfwFonts sansRegular size: 12;
				linkText: 'Glamorous Toolkit'
					at: 72 @ 700
					toUri: 'https://gtoolkit.com';
				image: GtPdfwImageExamples new translucentRasterImage
					in: (72 @ 600 extent: 30 @ 20);
				image: GtPdfwImageExamples new tinyJpeg in: (72 @ 500 extent: 20 @ 20)].
	^script
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bDocumentToFile [
	"WRITER.md §W3.3: writeTo:mode: writes a file with the options of the mode, here compact PDF/A-2b; the conformance entries come last in the catalog; the oracle and mutool read the file"
	<gtExample>
	| file execution bytes result |
	file := FileLocator temp / 'gtpdfw' / 'pdfa-2b.pdf'.
	file ensureDelete.
	execution := self pdfA2bDocumentScript writeTo: file
				mode: (GtPdfwCompactMode new withConformance: GtPdfwPdfA2b new).
	bytes := file binaryReadStreamDo: [:aStream | aStream upToEnd].
	self assert: (bytes asString
				includesSubstring: '/PageLabels << /Nums [0 << /S /D >> 1 << /S /r >>] >> /Outlines 19 0 R /PageMode /UseOutlines /Names << /Dests 21 0 R >> /Metadata 23 0 R /OutputIntents [<< /Type /OutputIntent /S /GTS_PDFA1 ').
	result := GtPdfwOracle checkWithMutool: bytes pageCount: 2.
	self assert: result isSuccess description: [result mismatches printString].
	self assert: (result checks collect: [:each | each number])
		equals: #(1 2 5).
	^execution
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bEmptyPage [
	"WRITER.md §W5.11: an empty page as PDF/A-2b; after the page tree come the metadata stream and the output profile, and the catalog names both"
	<gtExample>
	| script execution fileWriter catalog xmp |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4 do: [:page | ].
	execution := self executionOf: script in: self pdfA2bMode.
	fileWriter := GtPdfwNavigationExamples new fileWriterOf: execution.
	self
		assert: (fileWriter writtenEntries
				collect: [:each | each number -> each kindText]) asArray
		equals: 
			{4 -> 'Content'.
			3 -> 'Page'.
			2 -> 'Pages'.
			5 -> 'Metadata'.
			6 -> 'OutputProfile'.
			1 -> 'Catalog'}.
	catalog := self objectOf: 1 in: execution.
	self assert: catalog asArray
		equals: #('1 0 obj' '<< /Type /Catalog /Pages 2 0 R /Metadata 5 0 R /OutputIntents [<<' '/Type /OutputIntent' '/S /GTS_PDFA1' '/OutputConditionIdentifier (sRGB IEC61966-2.1)' '/RegistryName (http://www.color.org)' '/Info (sRGB IEC61966-2.1)' '/DestOutputProfile 6 0 R' '>>] >>' 'endobj').
	xmp := self xmpLinesOf: execution object: 5.
	self assert: xmp allButFirst asArray
		equals: #('<x:xmpmeta xmlns:x="adobe:ns:meta/">' '<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">' '<rdf:Description rdf:about="" xmlns:pdfaid="http://www.aiim.org/pdfa/ns/id/" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:pdf="http://ns.adobe.com/pdf/1.3/" xmlns:xmp="http://ns.adobe.com/xap/1.0/">' '<pdfaid:part>2</pdfaid:part>' '<pdfaid:conformance>B</pdfaid:conformance>' '</rdf:Description>' '</rdf:RDF>' '</x:xmpmeta>' '<?xpacket end="w"?>').
	self assert: (execution bytes asString
				includesSubstring: '<?xpacket begin="' , #[16rEF 16rBB 16rBF] asString
						, '" id="W5M0MpCehiHzreSzNTczkc9d"?>').
	self assert: (self objectOf: 5 in: execution) second
		equals: '<< /Type /Metadata /Subtype /XML /Length 495 >>'.
	self assert: (self objectOf: 6 in: execution) second
		equals: '<< /N 3 /Length 2313 /Filter /FlateDecode >>'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bLepiterExport [
	"WRITER.md §W11.1: the mode setting of an export gives a PDF/A-2b book, also when written to a file; the information of the export is repeated in its metadata"
	<gtExample>
	| file result text |
	file := FileLocator temp / 'gtpdfw' / 'pdfa-2b-export.pdf'.
	file ensureDelete.
	result := (GtPdfwLepiterExport
				page: (GtPdfwLepiterExamples new fixtures pageTitled: 'Annotations'))
				figures: GtPdfwNoFigures new;
				mode: (GtPdfwCompactMode new withConformance: GtPdfwPdfA2b new);
				exportTo: file.
	GtPdfwOracle assertedCheckOf: result execution.
	text := (file binaryReadStreamDo: [:aStream | aStream upToEnd]) asString.
	self
		assert: (text includesSubstring: '/OutputIntents [<< /Type /OutputIntent').
	self assert: (text
				includesSubstring: '<dc:title><rdf:Alt><rdf:li xml:lang="x-default">Annotations</rdf:li></rdf:Alt></dc:title>').
	^result
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bMode [
	"WRITER.md §W4.4: PDF/A-2b is an option of the write mode"
	<gtExample>
	| mode |
	mode := GtPdfwReadableMode new withConformance: GtPdfwPdfA2b new.
	self assert: mode conformance class equals: GtPdfwPdfA2b.
	self assert: mode description equals: 'readable'.
	^mode
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bRecordsDeepNesting [
	"WRITER.md §W5.11: PDF/A-2 allows graphics states nested 28 deep; deeper groups are a problem, and so are an image (its q) at depth 28 and a form drawn where its own nesting goes deeper; only under the conformance"
	<gtExample>
	| page image form drawn execution |
	page := GtPdfwScript new.
	page page: GtPdfwPageSize a4
		do: [:builder | self nest: 29 groupsIn: builder].
	execution := self executionOf: page in: self pdfA2bMode.
	self
		assert: (execution problems collect: [:each | each class -> each subject])
				asArray
		equals: {GtPdfwNestingTooDeep -> 29}.
	self assert: execution problems first statement
		equals: 'Graphics states are nested 29 deep, more than the conformance allows'.
	GtPdfwOracle assertedCheckOf: execution.
	self assert: page execution problems isEmpty.
	image := GtPdfwScript new.
	image page: GtPdfwPageSize a4
		do: 
			[:builder |
			self
				nest: 28
				groupsIn: builder
				drawing: 
					[:group |
					group image: GtPdfwImageExamples new tinyJpeg in: (0 @ 0 extent: 5 @ 5)]].
	execution := self executionOf: image in: self pdfA2bMode.
	self assert: (execution problems collect: [:each | each subject]) asArray
		equals: #(29).
	GtPdfwOracle assertedCheckOf: execution.
	form := GtPdfwForm bounds: (0 @ 0 extent: 50 @ 50)
				do: [:builder | self nest: 27 groupsIn: builder].
	self assert: form nestingDepth equals: 27.
	drawn := GtPdfwScript new.
	drawn page: GtPdfwPageSize a4
		do: 
			[:builder |
			builder form: form transform: GtPdfwMatrix identity.
			builder transform: (GtPdfwMatrix translation: 5 @ 5)
				do: [:group | group form: form transform: GtPdfwMatrix identity]].
	execution := self executionOf: drawn in: self pdfA2bMode.
	self assert: (execution problems collect: [:each | each subject]) asArray
		equals: #(29).
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bRejectsWhatItCannotHold [
	"WRITER.md §W5.11: PDF/A-2 needs a header version of at most 1.7 and an /ID, in either order of the options; information text must fit in XML"
	<gtExample>
	| values script |
	values := GtPdfwValueExamples new.
	values writerErrorOf: [self pdfA2bMode withHeaderVersion: '2.0']
		equals: 'PDF/A-2 needs a header version of at most 1.7, not 2.0'.
	values writerErrorOf: 
			[(GtPdfwReadableMode new withHeaderVersion: '2.0')
				withConformance: GtPdfwPdfA2b new]
		equals: 'PDF/A-2 needs a header version of at most 1.7, not 2.0'.
	values
		writerErrorOf: [self pdfA2bMode withDocumentId: GtPdfwNoDocumentId new]
		equals: 'PDF/A-2 needs a document /ID'.
	values writerErrorOf: 
			[(GtPdfwReadableMode new withDocumentId: GtPdfwNoDocumentId new)
				withConformance: GtPdfwPdfA2b new]
		equals: 'PDF/A-2 needs a document /ID'.
	self assert: (self pdfA2bMode withHeaderVersion: '1.5') headerVersion
		equals: '1.5'.
	script := GtPdfwScript new.
	script information: (GtPdfwDocumentInformation
				title: 'a' , (String with: (Character value: 1))).
	script page: GtPdfwPageSize a4 do: [:page | ].
	self assert: (script pdfBytesIn: GtPdfwReadableMode new) notEmpty.
	self
		assert: (([script pdfBytesIn: self pdfA2bMode] on: GtPdfwWriterError
				do: [:anError | anError messageText])
					endsWith: 'has the character U+0001, which XMP metadata cannot hold').
	^script
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bWithInformation [
	"WRITER.md §W5.11: every entry of the information dictionary is repeated as its XMP property, with the same value; & < > and CR are escaped, the date is written the XMP way"
	<gtExample>
	| information script execution xmp |
	information := GtPdfwNavigationExamples new everyEntryInformation
				withTitle: 'Grüße & <Maß>'.
	script := GtPdfwScript new.
	script information: information.
	script page: GtPdfwPageSize a4 do: [:page | ].
	execution := self executionOf: script in: self pdfA2bMode.
	xmp := self xmpLinesOf: execution object: 6.
	self assert: (xmp copyFrom: 7 to: 12) asArray
		equals: #('<dc:title><rdf:Alt><rdf:li xml:lang="x-default">Grüße &amp; &lt;Maß&gt;</rdf:li></rdf:Alt></dc:title>' '<dc:creator><rdf:Seq><rdf:li>Ann</rdf:li></rdf:Seq></dc:creator>' '<dc:description><rdf:Alt><rdf:li xml:lang="x-default">Tests</rdf:li></rdf:Alt></dc:description>' '<pdf:Keywords>pdf, writer</pdf:Keywords>' '<xmp:CreateDate>2026-12-04T09:05:07+01:30</xmp:CreateDate>' '<pdf:Producer>GtPdfw</pdf:Producer>').
	self assert: (xmp at: 13) equals: '</rdf:Description>'.
	self assert: (GtPdfwDocumentInformation
				xmlTextOf: 'a' , (String with: Character cr with: Character lf) , 'b')
		equals: 'a&#xD;' , (String with: Character lf) , 'b'.
	self assert: (GtPdfwDocumentInformation xmpDateOf: 'D:20260102030405Z')
		equals: '2026-01-02T03:04:05Z'.
	self
		assert: (GtPdfwDocumentInformation xmpDateOf: 'D:20260102030405-05''00')
		equals: '2026-01-02T03:04:05-05:00'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> pdfA2bWithoutProducer [
	"WRITER.md §W5.11: an information without producer gives metadata without pdf:Producer"
	<gtExample>
	| script execution xmp |
	script := GtPdfwScript new.
	script
		information: (GtPdfwDocumentInformation title: 'Report') withoutProducer.
	script page: GtPdfwPageSize a4 do: [:page | ].
	execution := self executionOf: script in: self pdfA2bMode.
	xmp := self xmpLinesOf: execution object: 6.
	self assert: (xmp copyFrom: 7 to: 8) asArray
		equals: #('<dc:title><rdf:Alt><rdf:li xml:lang="x-default">Report</rdf:li></rdf:Alt></dc:title>' '</rdf:Description>').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwConformanceExamples >> srgbProfile [
	"WRITER.md §W5.11: the output profile GtPdfw builds, an ICC version 2.1 display profile of sRGB with nine tags; the three curves share one table of 1024 points"
	<gtExample>
	| profile bytes offsets |
	profile := GtPdfwSrgbProfile new.
	bytes := profile bytes.
	self assert: bytes size equals: 2524.
	self assert: (bytes unsignedLongAt: 1 bigEndian: true) equals: bytes size.
	self assert: (bytes copyFrom: 9 to: 24)
		equals: #[2 16 0 0] , 'mntrRGB XYZ ' asByteArray.
	self assert: (bytes copyFrom: 37 to: 40) asString equals: 'acsp'.
	self assert: (bytes unsignedLongAt: 129 bigEndian: true) equals: 9.
	self
		assert: ((1 to: 9) collect: 
					[:each |
					(bytes copyFrom: 133 + (12 * (each - 1)) to: 136 + (12 * (each - 1)))
						asString])
				asArray
		equals: #('desc' 'cprt' 'wtpt' 'rXYZ' 'gXYZ' 'bXYZ' 'rTRC' 'gTRC' 'bTRC').
	offsets := (7 to: 9)
				collect: [:each | bytes unsignedLongAt: 137 + (12 * (each - 1)) bigEndian: true].
	self assert: offsets asSet size equals: 1.
	self
		assert: (#(0 512 1023) collect: 
					[:each |
					bytes unsignedShortAt: offsets first + 13 + (2 * each) bigEndian: true])
		equals: #(0 14057 65535).
	self
		assert: ((bytes unsignedShortAt: offsets first + 13 + (2 * 512)
				bigEndian: true)
					- ((((512 / 1023) asFloat + 0.055) / 1.055 raisedTo: 2.4) * 65535)) abs
				< 1.
	self assert: (GtPdfwFileWriterExamples new md5Of: bytes)
		equals: '1C7986D886C4FF3040AC99D8ECE52FB4'.
	^profile
]

{ #category : 'helpers' }
GtPdfwConformanceExamples >> xmpLinesOf: anExecution object: aNumber [
	"The lines of the XMP packet of a metadata stream object, decoded from UTF-8; the first is the packet header"
	| lines start stop |
	lines := (GtPdfwNavigationExamples new objectBytesOf: aNumber
				in: anExecution) asByteArray
				utf8Decoded lines.
	start := lines indexOf: 'stream'.
	stop := lines indexOf: 'endstream'.
	^(lines copyFrom: start + 1 to: stop - 1) asArray
]
