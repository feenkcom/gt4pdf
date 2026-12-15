"
I show text commands on pages: the bytes, records and font objects they write, the state tracker for fonts, missing glyphs, links over text and the errors of misuse.
"
Class {
	#name : 'GtPdfwTextExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'examples' }
GtPdfwTextExamples >> colouredAndTranslucentText [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						font: GtPdfwFonts sansRegular size: 12;
						fillColor: (Color red alpha: 0.5);
						text: 'Red' at: 72 @ 700;
						fillColor: Color red;
						fillRectangle: (72 @ 600 extent: 10 @ 10)].
	self assert: (self contentOf: execution)
		equals: (String lf
				join: #('% 2 text "Red" SourceSansPro-Regular 12 at 72 700 rgb 1 0 0 alpha 0.498' '/GS1 gs' '1 0 0 rg' 'BT' '/F1 12 Tf' '1 0 0 1 72 700 Tm' '<000100020003> Tj' 'ET' '% 3 fill rect 72 600 10 10 rgb 1 0 0' '/GS2 gs' '72 600 10 10 re' 'f' '')).
	self assert: (self writtenObjectsOf: execution)
		equals: #(#(4 'Content') #(10 'ExtGState') #(11 'ExtGState') #(3 'Page') #(5 'Font') #(6 'CIDFont') #(7 'FontDescriptor') #(8 'FontFile') #(9 'ToUnicode') #(2 'Pages') #(1 'Catalog')).
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwTextExamples >> contentOf: anExecution [
	^anExecution records first content asString
]

{ #category : 'examples' }
GtPdfwTextExamples >> emptyTextUsesNoFont [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						font: GtPdfwFonts sansRegular size: 12;
						text: '' at: 72 @ 700].
	self assert: (self contentOf: execution)
		equals: '% 2 text "" SourceSansPro-Regular 12 at 72 700' , String lf.
	self
		assert: execution records first commandRecords second operators isEmpty.
	self assert: (self writtenObjectsOf: execution)
		equals: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self assert: (self fontResourcesOf: execution) isEmpty.
	self assert: (execution bytes asString lines includes: '/Resources << >>').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwTextExamples >> escapeOf: aHexString [
	"WRITER.md §W6.4: a character outside 16r20-16r7E, a quote or a backslash is written as backslash, u and its hex digits"
	^(String with: (Character value: 92)) , 'u' , aHexString
]

{ #category : 'support' }
GtPdfwTextExamples >> executionOfPage: aBlock [
	| script |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4 do: aBlock.
	^script execution
]

{ #category : 'support' }
GtPdfwTextExamples >> fileWriterOf: anExecution [
	^anExecution target documentWriter fileWriter
]

{ #category : 'support' }
GtPdfwTextExamples >> fontResourcesOf: anExecution [
	^anExecution target documentWriter fontResources
]

{ #category : 'examples' }
GtPdfwTextExamples >> groupRestoresTheFont [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page font: GtPdfwFonts sansRegular size: 12.
					page group: [:group | group text: 'In' at: 72 @ 700].
					page text: 'Out' at: 72 @ 680].
	self
		assert: (execution records first commandRecords
				collect: [:each | ' ' join: each operators]) asArray
		equals: #('' 'q' 'BT Tf Tm Tj ET' 'Q' 'BT Tf Tm Tj ET' '').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwTextExamples >> helloWorldCompact [
	"WRITER.md §W4.4: compact mode writes the same operators without comment lines"
	<gtExample>
	| execution |
	execution := (GtPdfwExecution
				inMemorySource: self helloWorldScript commandSource
				mode: GtPdfwCompactMode new
				recording: GtPdfwRecordAll new)
				run;
				yourself.
	GtPdfwOracle assertedCheckOf: execution.
	self assert: (execution records first content asString lines
				noneSatisfy: [:each | each beginsWith: '%']).
	self assert: execution bytes
		equals: (self helloWorldScript pdfBytesIn: GtPdfwCompactMode new).
	^execution
]

{ #category : 'examples' }
GtPdfwTextExamples >> helloWorldExecution [
	<gtExample>
	| execution record |
	execution := self helloWorldScript execution.
	self assert: (self contentOf: execution)
		equals: (String lf
				join: #('% 2 text "Hello, World" SourceSansPro-Regular 12 at 72 700' 'BT' '/F1 12 Tf' '1 0 0 1 72 700 Tm' '<000100020003000300040005000600070004000800030009> Tj' 'ET' '')).
	self assert: execution records first content size equals: 147.
	self assert: (self md5Of: execution records first content)
		equals: '343DE957D542E1CB49D127D9EDA6C2D1'.
	record := execution records first commandRecords second.
	self assert: record interval equals: (1 to: 147).
	self assert: record operators asArray equals: #('BT' 'Tf' 'Tm' 'Tj' 'ET').
	self assert: record objects isEmpty.
	self assert: (self writtenObjectsOf: execution)
		equals: #(#(4 'Content') #(3 'Page') #(5 'Font') #(6 'CIDFont') #(7 'FontDescriptor') #(8 'FontFile') #(9 'ToUnicode') #(2 'Pages') #(1 'Catalog')).
	self
		assert: (#(3 5 6 7) collect: [:each | self md5OfObject: each in: execution])
		equals: #('AA56E6679FBF05C31CC6F2CC74ABDE66' 'D6A643771E2A0968FF996DAD95613735' 'B697FA39C5A605D07BD9FB0222AA6734' 'C505AFA73E0ECA6CEC6DC0ECC39C9DA1').
	self assert: execution problems isEmpty.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwTextExamples >> helloWorldFontObjects [
	<gtExample>
	| execution resource fontFile toUnicode |
	execution := self helloWorldExecution.
	resource := (self fontResourcesOf: execution) first.
	self assert: resource name equals: 'F1'.
	self assert: (resource references collect: [:each | each number])
		equals: #(5 6 7 8 9).
	self assert: resource codeCount equals: 9.
	self
		assert: (resource codes allSatisfy: [:each | each firstCommandIndex = 2]).
	fontFile := self streamOfObject: 8 in: execution.
	self assert: (fontFile at: 'Length1') value equals: 4376.
	self assert: (self md5Of: fontFile contentBytes)
		equals: 'BAC6B2097770CF0477181F7E1B000D7C'.
	toUnicode := self streamOfObject: 9 in: execution.
	self assert: toUnicode contentBytes size equals: 457.
	self assert: (self md5Of: toUnicode contentBytes)
		equals: '686F040349E9CE9C4306EC5217A35133'.
	self assert: resource subset bytes equals: fontFile contentBytes.
	self assert: (execution bytes asString lines
				includes: '/BaseFont /VFOICO+SourceSansPro-Regular').
	^resource
]

{ #category : 'examples' }
GtPdfwTextExamples >> helloWorldScript [
	<gtExample>
	| script |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page
				font: GtPdfwFonts sansRegular size: 12;
				text: 'Hello, World' at: 72 @ 700].
	self assert: (script commands collect: [:each | each description])
		equals: #('begin page 595.2756 841.8898' 'text "Hello, World" SourceSansPro-Regular 12 at 72 700' 'end page').
	self assert: script commands second bounds
		equals: (72 @ (700 - (273 * 12 / 1000))
				corner: (72 + (61608 / 1000)) @ (700 + (984 * 12 / 1000))).
	^script
]

{ #category : 'examples' }
GtPdfwTextExamples >> helloWorldWithMutool [
	<gtExample>
	^GtPdfwOracle assertedCheckWithMutoolOf: self helloWorldExecution
]

{ #category : 'examples' }
GtPdfwTextExamples >> italicDescriptor [
	<gtExample>
	| execution lines |
	execution := self executionOfPage: 
					[:page |
					page
						font: GtPdfwFonts sansItalic size: 12;
						text: 'Italic' at: 72 @ 700].
	lines := execution bytes asString lines.
	self assert: (lines includes: '/Flags 96').
	self assert: (lines includes: '/ItalicAngle -11').
	self assert: (lines includes: '/FontBBox [-211 -283 1106 969]').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwTextExamples >> linkText [
	<gtExample>
	| script link run |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page
				font: GtPdfwFonts sansRegular size: 12;
				linkText: 'gtoolkit.com'
					at: 72 @ 600
					toUri: 'https://gtoolkit.com';
				linkText: 'start'
					at: 72 @ 580
					toDestination: 'start';
				destination: 'start' top: 800].
	run := script commands second glyphRun.
	link := script commands third.
	self assert: link rectangle
		equals: (72 @ (600 - (273 * 12 / 1000))
				corner: (72 + run width) @ (600 + (984 * 12 / 1000))).
	self assert: link description
		equals: 'link 72 596.724 ' , (GtPdfwDescriptionText real: run width)
				, ' 15.084 to uri https://gtoolkit.com'.
	self assert: (script commands fifth description
				endsWith: 'to destination "start"').
	self assert: script execution problems isEmpty.
	GtPdfwOracle assertedCheckOf: script execution.
	^script
]

{ #category : 'examples' }
GtPdfwTextExamples >> manyMissingGlyphs [
	"WRITER.md §W12: 2000 distinct characters without a glyph, written twice, are 2000 problems in first-use order with their repeats. The writer's GtPdfwProblemList finds a repeat by its identifying key, so adding stays linear; this example shows the case, it does not time it"
	<gtExample>
	| text execution |
	text := String new: 2000
				streamContents: 
					[:aStream |
					0 to: 1999 do: [:each | aStream nextPut: (Character value: 16r4E00 + each)]].
	execution := self executionOfPage: 
					[:page |
					page font: GtPdfwFonts sansRegular size: 10.
					2 timesRepeat: [page text: text at: 72 @ 700]].
	self assert: execution problems size equals: 2000.
	self assert: execution problems first description
		equals: 'No glyph for U+4E00 in SourceSansPro-Regular (2 times)'.
	self assert: execution problems last description
		equals: 'No glyph for U+55CF in SourceSansPro-Regular (2 times)'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwTextExamples >> md5Of: aByteArray [
	^(MD5 hashMessage: aByteArray) hex asUppercase
]

{ #category : 'support' }
GtPdfwTextExamples >> md5OfObject: aNumber in: anExecution [
	^((self fileWriterOf: anExecution) writtenEntries
		detect: [:each | each number = aNumber]) md5String
]

{ #category : 'examples' }
GtPdfwTextExamples >> missingGlyphs [
	<gtExample>
	| execution han resource |
	han := String with: (Character value: 16r4E2D).
	execution := self executionOfPage: 
					[:page |
					page
						font: GtPdfwFonts sansRegular size: 12;
						text: 'a' , han , han at: 72 @ 700;
						text: han at: 72 @ 680].
	self
		assert: (execution problems collect: [:each | each description]) asArray
		equals: #('No glyph for U+4E2D in SourceSansPro-Regular (3 times)').
	self assert: execution problems first class equals: GtPdfwMissingGlyph.
	self assert: execution problems first subject
		equals: 
			{'SourceSansPro-Regular'.
			Character value: 16r4E2D}.
	self assert: execution problems first originSummary kind
		equals: 'Smalltalk'.
	resource := (self fontResourcesOf: execution) first.
	self
		assert: (resource codes collect: 
					[:each |
					
					{each glyph.
					each text}])
				asArray
		equals: 
			{
			{GtPdfwFonts sansRegular glyphOf: $a.
			'a'}.

			{0.
			han}}.
	self assert: (resource toUnicodeText lines includes: '<0002> <4E2D>').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwTextExamples >> sameFontWritesOneTf [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						font: GtPdfwFonts sansRegular size: 12;
						text: 'Hello' at: 72 @ 700;
						text: 'World' at: 72 @ 680;
						font: GtPdfwFonts sansRegular size: 10;
						text: 'Hello' at: 72 @ 660].
	self
		assert: (execution records first commandRecords
				collect: [:each | ' ' join: each operators]) asArray
		equals: #('' 'BT Tf Tm Tj ET' 'BT Tm Tj ET' 'BT Tf Tm Tj ET' '').
	self assert: ((self contentOf: execution) lines
				select: [:each | each endsWith: 'Tf'])
		equals: #('/F1 12 Tf' '/F1 10 Tf').
	self assert: ((self contentOf: execution) lines
				select: [:each | each endsWith: 'Tj'])
		equals: #('<00010002000300030004> Tj' '<00050004000600030007> Tj' '<00010002000300030004> Tj').
	self assert: (self fontResourcesOf: execution) size equals: 1.
	self
		assert: ((self fontResourcesOf: execution) first codes
				collect: [:each | each firstCommandIndex]) asArray
		equals: #(2 2 2 2 3 3 3).
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwTextExamples >> streamOfObject: aNumber in: anExecution [
	"Read back with GtPdfi, which decodes the Flate data in Smalltalk"
	^((GtPdfiDocument
		bytes: anExecution bytes
		name: 'GtPdfw'
		backend: GtPdfiNoBackend new) objects
		detect: [:each | each number = aNumber]) value
]

{ #category : 'examples' }
GtPdfwTextExamples >> subsetWithTooManyGlyphs [
	"OpenType maxp: a font holds at most 65,535 glyphs, so 65,535 codes and .notdef are one glyph too many: a writer error, not a failure deep in the subset tables"
	<gtExample>
	| error |
	error := 
			[GtPdfwFontSubset face: GtPdfwFonts sansRegular
				codeGlyphs: (Array new: 65535 withAll: 0)]
					on: GtPdfwWriterError
					do: [:anError | anError].
	self assert: error messageText
		equals: 'A font subset of 65536 glyphs is larger than the 65535 glyphs a font can hold'.
	^error
]

{ #category : 'examples' }
GtPdfwTextExamples >> textDescriptions [
	"WRITER.md §W6.2: the colour is described unless it is opaque black"
	<gtExample>
	| face commands expected |
	face := GtPdfwFonts sansRegular.
	commands :=
			{GtPdfwTextCommand
				glyphRun: (face glyphRunFor: 'Hi' size: 12)
				at: 72 @ 700
				color: Color red.
			GtPdfwTextCommand
				glyphRun: (face glyphRunFor: 'Hi' size: 21 / 2)
				at: 72 @ 700
				color: (Color red alpha: 0.5).
			GtPdfwTextCommand
				glyphRun: (face
						glyphRunFor: 'Gr'
								, (String with: (Character value: 16rFC) with: (Character value: 16rDF))
									, 'e "x"'
						size: 12)
				at: 72 @ 700
				color: Color black.
			GtPdfwTextCommand
				glyphRun: (GtPdfwFonts monoBold glyphRunFor: '' size: 9)
				at: 0 @ 0
				color: (Color black alpha: 0.5)}.
	expected :=
			{'text "Hi" SourceSansPro-Regular 12 at 72 700 rgb 1 0 0'.
			'text "Hi" SourceSansPro-Regular 10.5 at 72 700 rgb 1 0 0 alpha 0.498'.
			'text "Gr' , (self escapeOf: '00FC') , (self escapeOf: '00DF') , 'e '
				, (self escapeOf: '0022') , 'x'
				, (self escapeOf: '0022') , '" SourceSansPro-Regular 12 at 72 700'.
			'text "" SourceCodePro-Bold 9 at 0 0 rgb 0 0 0 alpha 0.498'}.
	self assert: (commands collect: [:each | each description])
		equals: expected.
	^commands
]

{ #category : 'examples' }
GtPdfwTextExamples >> textOutsidePage [
	<gtExample>
	| error |
	error := GtPdfwDrawingExamples new errorOf: 
					{GtPdfwTextCommand
						glyphRun: (GtPdfwFonts sansRegular glyphRunFor: 'x' size: 12)
						at: 0 @ 0
						color: Color black}.
	self assert: error reason equals: 'outside a page'.
	self assert: error command class equals: GtPdfwTextCommand.
	^error
]

{ #category : 'examples' }
GtPdfwTextExamples >> textWithAdjustments [
	"WRITER.md §W7.3: an adjustment of 120 on the first glyph is written in the TJ array and makes the run 120/1000 of the size narrower"
	<gtExample>
	| face run execution |
	face := GtPdfwFonts sansRegular.
	run := GtPdfwGlyphRun
				face: face
				size: 12
				entries: ((face glyphRunFor: 'AVA' size: 12) entries withIndexCollect: 
							[:each :index |
							GtPdfwGlyphEntry
								glyph: each glyph
								text: each text
								advance: each advance
								adjustment: (index = 1 ifTrue: [120] ifFalse: [0])])
				missingCharacters: #().
	execution := self
				executionOfPage: [:page | page glyphRun: run at: 72 @ 700].
	self assert: ((self contentOf: execution) lines
				select: [:each | each endsWith: 'TJ'])
		equals: #('[<0001> 120 <00020001>] TJ').
	self assert: run width
		equals: (face glyphRunFor: 'AVA' size: 12) width - (120 * 12 / 1000).
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwTextExamples >> textWithoutFont [
	<gtExample>
	| error |
	error := [self executionOfPage: [:page | page text: 'No font' at: 72 @ 700]]
				on: GtPdfwCommandError
				do: [:anError | anError].
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason equals: 'no font is set for the text "No font"'.
	^error
]

{ #category : 'examples' }
GtPdfwTextExamples >> tooManyCodes [
	"WRITER.md §W7.4: with .notdef a font holds at most 65,535 glyphs, so the 65,535th code of a resource is an error and a known pair still has its code"
	<gtExample>
	| resource face error |
	face := GtPdfwFonts sansRegular.
	resource := GtPdfwFontResource
				face: face
				name: 'F1'
				references: ((5 to: 9) collect: [:each | GtPdfwReference number: each]).
	resource
		codesOf: (face glyphRunFor: ((16r20000 to: 16r20000 + 65533)
						collect: [:each | Character value: each]
						as: String)
				size: 12)
		commandIndex: 2.
	self assert: resource codeCount equals: 65534.
	error := 
			[resource
				codeOfGlyph: 0
				text: (String with: (Character value: 16r2FFFF))
				commandIndex: 3]
					on: GtPdfwWriterError
					do: [:anError | anError].
	self assert: error class equals: GtPdfwWriterError.
	self assert: resource codeCount equals: 65534.
	self assert: (resource
				codeOfGlyph: 0
				text: (String with: (Character value: 16r20000))
				commandIndex: 4)
		equals: 1.
	^resource
]

{ #category : 'examples' }
GtPdfwTextExamples >> twoFaces [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						font: GtPdfwFonts sansRegular size: 12;
						text: 'Sans' at: 72 @ 700;
						font: GtPdfwFonts monoRegular size: 12;
						text: 'Mono' at: 72 @ 680;
						font: GtPdfwFonts sansRegular size: 12;
						text: 'Sans' at: 72 @ 660].
	self
		assert: ((self fontResourcesOf: execution) collect: 
					[:each |
					
					{each name.
					each face postScriptName.
					each references collect: [:reference | reference number]}])
		equals: #(#('F1' 'SourceSansPro-Regular' #(5 6 7 8 9)) #('F2' 'SourceCodePro-Regular' #(10 11 12 13 14))).
	self assert: ((self contentOf: execution) lines
				select: [:each | each endsWith: 'Tf'])
		equals: #('/F1 12 Tf' '/F2 12 Tf' '/F1 12 Tf').
	self assert: (self writtenObjectsOf: execution)
		equals: #(#(4 'Content') #(3 'Page') #(5 'Font') #(6 'CIDFont') #(7 'FontDescriptor') #(8 'FontFile') #(9 'ToUnicode') #(10 'Font') #(11 'CIDFont') #(12 'FontDescriptor') #(13 'FontFile') #(14 'ToUnicode') #(2 'Pages') #(1 'Catalog')).
	self assert: (execution bytes asString lines
				includes: '/Resources << /Font << /F1 5 0 R /F2 10 0 R >> >>').
	self assert: (execution bytes asString lines includes: '/Flags 33').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwTextExamples >> writtenObjectsOf: anExecution [
	^((self fileWriterOf: anExecution) writtenEntries collect: 
			[:each |
			
			{each number.
			each kind}])
		asArray
]
