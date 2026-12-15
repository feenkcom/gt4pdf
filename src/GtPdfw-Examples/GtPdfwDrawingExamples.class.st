"
I show the drawing commands on pages: their descriptions, the bytes the PDF target writes for each, the shapes page, links and destinations, and the errors of misplaced commands.
"
Class {
	#name : 'GtPdfwDrawingExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'support' }
GtPdfwDrawingExamples >> aloneCommandDescription: anExecution [
	^(anExecution records first commandRecords at: 2) command description
]

{ #category : 'support' }
GtPdfwDrawingExamples >> assert: anExecution contentSize: anInteger md5: aString [
	| content |
	content := anExecution records first content.
	self assert: content size equals: anInteger.
	self assert: (self md5Of: content) equals: aString
]

{ #category : 'support' }
GtPdfwDrawingExamples >> assert: anExecution fileSize: anInteger md5: aString id: anIdString [
	| bytes |
	bytes := anExecution bytes.
	self assert: bytes size equals: anInteger.
	self assert: (self md5Of: bytes) equals: aString.
	self assert: (self fileWriterOf: anExecution) documentId hex asUppercase
		equals: anIdString
]

{ #category : 'support' }
GtPdfwDrawingExamples >> assertNoProblems: anExecution [
	self assert: anExecution problems isEmpty
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> beginPageInsidePage [
	<gtExample>
	| error |
	error := self errorOf: 
					{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
					GtPdfwBeginPageCommand pageSize: GtPdfwPageSize letter}.
	self assert: error reason equals: 'inside a page'.
	self assert: error command description equals: 'begin page 612 792'.
	^error
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> clipGroupAlone [
	<gtExample>
	| execution |
	execution := self
				executionOfPage: [:page | page clip: (72 @ 400 extent: 100 @ 100) do: [:group | ]].
	self assert: ((execution records first commandRecords copyFrom: 2 to: 3)
				collect: [:each | each command description])
		equals: #('group matrix 1 0 0 1 0 0 clip rect 72 400 100 100' 'end group').
	self assert: execution records first content asString
		equals: (String lf
				join: #('% 2 group matrix 1 0 0 1 0 0 clip rect 72 400 100 100' 'q' '72 400 100 100 re' 'W' 'n' '% 3 end group' 'Q' '')).
	self
		assert: execution
		contentSize: 94
		md5: '5B09A61494C145516C55EAF38652E375'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 618
		md5: '4355464A4C6599BD881FA3FA08488C9C'
		id: 'A215C5979004D26ABB17FF526CF22084'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> colourComponentsByTheRealRule [
	<gtExample>
	| command |
	command := GtPdfwFillCommand
				path: (GtPdfwPath rectangle: (0 @ 0 extent: 10 @ 10))
				color: (Color gray: 0.4)
				rule: GtPdfwNonZeroRule new.
	self assert: command description
		equals: 'fill rect 0 0 10 10 rgb 0.3998 0.3998 0.3998'.
	self
		assert: (GtPdfwFillCommand
				path: command path
				color: (Color red alpha: 0.5)
				rule: GtPdfwEvenOddRule new) description
		equals: 'fill rect 0 0 10 10 even-odd rgb 1 0 0 alpha 0.498'.
	^command
]

{ #category : 'support' }
GtPdfwDrawingExamples >> commandErrorOf: aScript [
	^
	[aScript execution.
	self assert: false description: 'a GtPdfwCommandError was expected']
			on: GtPdfwCommandError
			do: [:anError | anError]
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> commandsWriteTheSameBytesTwice [
	<gtExample>
	| commands first second |
	commands := self shapesScript commands.
	first := (GtPdfwScript commands: commands) pdfBytes.
	second := (GtPdfwScript commands: commands) pdfBytes.
	self assert: first equals: second.
	self assert: first equals: self shapesPdf bytes.
	self assert: (GtPdfwOracle check: first pageCount: 1) isSuccess.
	^first
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> compactWriteBuildsNoDescriptions [
	"WRITER.md §W4.4: a compact write writes no comment lines and so never asks a command for its description; a readable write does (§W6.4)"
	<gtExample>
	| script bytes error |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			script add: (GtPdfwUndescribedFillCommand
						path: ((GtPdfwPathBuilder new)
								rectangle: (72 @ 72 extent: 100 @ 50);
								path)
						color: Color blue
						rule: GtPdfwNonZeroRule new)].
	bytes := script pdfBytesIn: GtPdfwCompactMode new.
	self assert: (GtPdfwOracle check: bytes pageCount: 1) isSuccess.
	error := 
			[script pdfBytes.
			nil] on: Error do: [:anError | anError].
	self assert: error messageText
		equals: 'The description of this command was built'.
	^bytes
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> descriptionsQuoteText [
	<gtExample>
	| command escape |
	command := GtPdfwDestinationCommand
				name: 'Gr'
						, (String with: (Character value: 16rFC) with: (Character value: 16rDF))
							, 'e "a' , (String with: $\)
						, 'b" ' , (String with: (Character value: 16r1F600))
				top: 1 / 3.
	escape := (String with: $\) , 'u'.
	self assert: command description
		equals: 'destination "Gr' , escape , '00FC' , escape , '00DFe ' , escape
				, '0022a' , escape
				, '005Cb' , escape
				, '0022 ' , escape
				, '01F600" top 0.3333'.
	self assert: (command description
				allSatisfy: [:each | each asInteger between: 16r20 and: 16r7E]).
	^command
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> destinationAlone [
	<gtExample>
	| execution |
	execution := self
				executionOfPage: [:page | page destination: 'start' top: 800].
	self assert: (self aloneCommandDescription: execution)
		equals: 'destination "start" top 800'.
	self
		assert: execution
		contentSize: 32
		md5: '776A056CBE9F56003C1305830A762A69'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(5 'Names') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 661
		md5: '667E8C11FE5BC7891F0F1E6141FE9FD3'
		id: '49EFC9E51AA06F34A7E3960E5B853571'.
	GtPdfwFileWriterExamples assert: execution object: 5 md5: '275FB1D8F10BE763D1B7FFC42CC82FA2'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> duplicateDestinations [
	"WRITER.md §W5.6: a destination defined three times is one problem that counts the two later definitions; the first definition is kept"
	<gtExample>
	| execution problem |
	execution := self executionOfPage: 
					[:page |
					page
						destination: 'start' top: 800;
						destination: 'start' top: 700;
						destination: 'start' top: 600;
						destination: 'b' top: 500;
						destination: 'B' top: 400].
	self assert: execution problems size equals: 1.
	problem := execution problems first.
	self assert: problem class equals: GtPdfwDuplicateDestination.
	self assert: problem count equals: 2.
	self assert: problem description
		equals: 'A later definition of destination "start" is ignored; the first definition is kept (2 times)'.
	self assert: problem originSummary kind equals: 'Smalltalk'.
	self assert: (execution bytes asString lines
				includes: '<< /Names [(B) [3 0 R /XYZ 0 400 0] (b) [3 0 R /XYZ 0 500 0] (start) [3 0 R /XYZ 0 800 0]] >>').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> emptyBounds [
	"What covers no area has empty bounds: the end of a group, and a path that only closes"
	<gtExample>
	| endGroup closeOnly |
	endGroup := GtPdfwEndGroupCommand new.
	closeOnly := GtPdfwPath build: [:builder | builder close].
	self assert: endGroup bounds isEmpty.
	self assert: closeOnly bounds isEmpty.
	^
	{endGroup.
	closeOnly}
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> endGroupWithoutGroup [
	<gtExample>
	| error |
	error := self errorOf: 
					{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
					GtPdfwEndGroupCommand new.
					GtPdfwEndPageCommand new}.
	self assert: error reason equals: 'no group is open'.
	^error
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> endPageWithOpenGroup [
	<gtExample>
	| error |
	error := self errorOf: 
					{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
					GtPdfwBeginGroupCommand transform: GtPdfwMatrix identity
						clip: GtPdfwNoClip new.
					GtPdfwEndPageCommand new}.
	self assert: error reason equals: 'groups still open'.
	self assert: error command description equals: 'end page'.
	^error
]

{ #category : 'support' }
GtPdfwDrawingExamples >> errorOf: aCollectionOfCommands [
	^self commandErrorOf: (GtPdfwScript commands: aCollectionOfCommands)
]

{ #category : 'support' }
GtPdfwDrawingExamples >> executionOfPage: aBlock [
	| script |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4 do: aBlock.
	^script execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> extGStatesSharedAcrossPages [
	<gtExample>
	| script execution |
	script := GtPdfwScript new.
	2 timesRepeat: 
			[script page: GtPdfwPageSize a4
				do: 
					[:page |
					page
						fillColor: (Color red alpha: 0.5);
						strokeColor: (Color blue alpha: 0.5);
						fillRectangle: (0 @ 0 extent: 10 @ 10);
						strokeRectangle: (0 @ 0 extent: 10 @ 10)]].
	execution := script execution.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'ExtGState') #(6 'ExtGState') #(3 'Page') #(8 'Content') #(7 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: (execution records collect: [:each | ' ' join: each operators])
				asArray
		equals: #('gs rg re f gs RG re S' 'gs rg re f gs RG re S').
	self
		assert: (execution bytes asString lines
				select: [:each | each beginsWith: '/Resources']) asSet
				size
		equals: 1.
	self assert: (execution bytes asString lines
				includes: '<< /Type /ExtGState /CA 0.498 >>').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwDrawingExamples >> fileWriterOf: anExecution [
	^anExecution target documentWriter fileWriter
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> fillAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						fillColor: Color blue;
						fillRectangle: (72 @ 700 extent: 100 @ 50)].
	self assert: (self aloneCommandDescription: execution)
		equals: 'fill rect 72 700 100 50 rgb 0 0 1'.
	self assert: execution records first content asString
		equals: (String lf
				join: #('% 2 fill rect 72 700 100 50 rgb 0 0 1' '0 0 1 rg' '72 700 100 50 re' 'f' '')).
	self
		assert: execution
		contentSize: 66
		md5: 'FAA12F4EFA8144D652A07E47B02BA822'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 590
		md5: '8F515EDC6ABDC756F71FE82C68CDEBAB'
		id: '38A2E99CE0A17523FC706D50E66A0575'.
	GtPdfwFileWriterExamples assert: execution object: 3 md5: 'EE051CC658A7196FB395088CD81FBD3C'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> fillBlackAlone [
	<gtExample>
	| execution |
	execution := self
				executionOfPage: [:page | page fillRectangle: (72 @ 700 extent: 100 @ 50)].
	self assert: (self aloneCommandDescription: execution)
		equals: 'fill rect 72 700 100 50 rgb 0 0 0'.
	self
		assert: execution
		contentSize: 57
		md5: 'D78CD07B01C3C17E331BCAEB66B3383F'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 581
		md5: '39F5C1F344E55809788DF4E3C421E6AB'
		id: '3D731EE3CA464C5F90D7C04FF42CE054'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> fillEvenOddAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						fillColor: Color blue;
						fillPath: 
								[:path |
								path
									moveTo: 0 @ 0;
									lineTo: 100 @ 0;
									lineTo: 50 @ 80;
									close]
							rule: GtPdfwEvenOddRule new].
	self assert: (self aloneCommandDescription: execution)
		equals: 'fill path 4 segments even-odd rgb 0 0 1'.
	self
		assert: execution
		contentSize: 80
		md5: 'BA8B24F9470CD89DB5945AA528258A24'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 604
		md5: '7ED52192903A8162C3A8D2D174C4A423'
		id: 'E267013CD29B6A4105A53336B383BB5F'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> fillOutsidePage [
	<gtExample>
	| error |
	error := self errorOf: 
					{GtPdfwFillCommand
						path: (GtPdfwPath rectangle: (0 @ 0 extent: 10 @ 10))
						color: Color blue
						rule: GtPdfwNonZeroRule new}.
	self assert: error reason equals: 'outside a page'.
	self assert: error messageText
		equals: 'outside a page: fill rect 0 0 10 10 rgb 0 0 1'.
	^error
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> groupWithEvenOddClipPath [
	<gtExample>
	| command |
	command := GtPdfwBeginGroupCommand transform: GtPdfwMatrix identity
				clip: (GtPdfwClip
						path: (GtPdfwPath build: 
									[:builder |
									builder
										moveTo: 0 @ 0;
										lineTo: 100 @ 0;
										lineTo: 50 @ 80;
										close])
						rule: GtPdfwEvenOddRule new).
	self assert: command description
		equals: 'group matrix 1 0 0 1 0 0 clip path 4 segments even-odd'.
	self assert: command bounds equals: (0 @ 0 corner: 100 @ 80).
	^command
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> highlightedBytesOfARecord [
	"WRITER.md §W13: the Bytes view of a command record highlights exactly the bytes of its interval in the page content"
	<gtExample>
	| record text highlighted |
	record := self shapesRecords at: 12.
	text := record contentRecord highlightedTextOf: record interval.
	highlighted := (1 to: text size) select: 
					[:index |
					(text attributesAt: index)
						anySatisfy: [:each | each isKindOf: BlTextUnderlayAttribute]].
	self assert: highlighted asArray equals: (620 to: 710) asArray.
	self assert: (text asString copyFrom: 620 to: 710) lines first
		equals: '% 12 fill rect 300 600 100 100 rgb 1 0 0 alpha 0.498'.
	^record
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> linkAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page link: (72 @ 616 extent: 60 @ 14) toUri: 'https://gtoolkit.com'].
	self assert: (self aloneCommandDescription: execution)
		equals: 'link 72 616 60 14 to uri https://gtoolkit.com'.
	self
		assert: execution
		contentSize: 50
		md5: '8F8363F9BCCFD73989CCBA4AED07749E'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Annotation') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 748
		md5: 'BFE18BC1951984F2C75B3248D15CC518'
		id: '465DE94D1BD24D777E531842D85B29B3'.
	GtPdfwFileWriterExamples assert: execution object: 5 md5: '99E9626111310C4C90E9C5E4CEB5A6DA'.
	GtPdfwFileWriterExamples assert: execution object: 3 md5: '97B556E4779B644C3FF0EC333AA3D2E5'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> linkToDestinationAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						link: (72 @ 616 extent: 60 @ 14) toDestination: 'start';
						destination: 'start' top: 800].
	self assert: ((execution records first commandRecords copyFrom: 2 to: 3)
				collect: [:each | each command description])
		equals: #('link 72 616 60 14 to destination "start"' 'destination "start" top 800').
	self
		assert: execution
		contentSize: 77
		md5: '81916F46D184F5B511722931BC944517'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Annotation') #(3 'Page') #(2 'Pages') #(6 'Names') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 849
		md5: '26F11D0B9EA0661DE081C20E009067BA'
		id: '759060D2E06083C2D41DF139763E61C4'.
	GtPdfwFileWriterExamples assert: execution object: 5 md5: '287A362534DCB68CB7D3CDFB836BC33C'.
	GtPdfwFileWriterExamples assert: execution object: 6 md5: '4E38DEE3CEC9B483C922546DE91FA906'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> linkToNonAsciiUriAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page link: (72 @ 616 extent: 60 @ 14)
						toUri: 'https://gtoolkit.com/a b/Gr'
								, (String with: (Character value: 16rFC) with: (Character value: 16rDF))
									, 'e'].
	self assert: (self aloneCommandDescription: execution)
		equals: 'link 72 616 60 14 to uri https://gtoolkit.com/a%20b/Gr%C3%BC%C3%9Fe'.
	self
		assert: execution
		contentSize: 72
		md5: '483B79F489D136EB8070CB6E24A4436F'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Annotation') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 792
		md5: 'A69B7754AA917DC7E087F7AB6A88E569'
		id: '5DA3AD3F09BBC28ABC0F064F1AD19442'.
	GtPdfwFileWriterExamples assert: execution object: 5 md5: 'EAF765F915C2269CC32B213E7AB5A5E7'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> linkToUndefinedDestinationAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page link: (72 @ 616 extent: 60 @ 14) toDestination: 'nowhere'].
	self assert: (self aloneCommandDescription: execution)
		equals: 'link 72 616 60 14 to destination "nowhere"'.
	self
		assert: execution
		contentSize: 47
		md5: 'B50C7EBBB90CBDF66A359F93CE272B42'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Annotation') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 716
		md5: '72FABE5BB59A2242E9E704A42CFCADA7'
		id: 'E1D259BA87A4BECA2B888376EFD64618'.
	GtPdfwFileWriterExamples assert: execution object: 5 md5: '11D368F87D5C6AD94BCBE02B9628A817'.
	self assert: execution problems size equals: 1.
	self assert: execution problems first class
		equals: GtPdfwUndefinedDestination.
	self assert: execution problems first subject equals: 'nowhere'.
	self assert: execution problems first description
		equals: 'Destination "nowhere" is linked to but never defined'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> matrixRotationThenTranslation [
	<gtExample>
	| matrix |
	matrix := (GtPdfwMatrix rotation: 30)
				* (GtPdfwMatrix translation: 300 @ 300).
	self assert: matrix description equals: '0.866 0.5 -0.5 0.866 300 300'.
	self assert: (matrix transform: 0 @ 0) equals: 300 @ 300.
	self assert: matrix isIdentity not.
	self assert: GtPdfwMatrix identity isIdentity.
	self assert: (GtPdfwMatrix rotation: 0) isIdentity.
	self assert: (GtPdfwMatrix scale: 2) description equals: '2 0 0 2 0 0'.
	self assert: (GtPdfwMatrix scale: 2 @ 3) description equals: '2 0 0 3 0 0'.
	self
		assert: ((GtPdfwMatrix translation: 10 @ 0) * (GtPdfwMatrix scale: 2))
				description
		equals: '2 0 0 2 20 0'.
	^matrix
]

{ #category : 'support' }
GtPdfwDrawingExamples >> md5Of: aByteArray [
	^(MD5 hashMessage: aByteArray) hex asUppercase
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> pathWithCurve [
	<gtExample>
	| path |
	path := GtPdfwPath build: 
					[:builder |
					builder
						moveTo: 72 @ 350;
						lineTo: 300 @ 350;
						curveTo: 400 @ 250
							via: 320 @ 350
							and: 400 @ 300].
	self assert: path description equals: 'path 3 segments'.
	self assert: (path segments collect: [:each | each operator])
		equals: #('m' 'l' 'c').
	self assert: path segments last description
		equals: '320 350 400 300 400 250 c'.
	self assert: path bounds equals: (72 @ 250 corner: 400 @ 350).
	^path
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> pathsThatCannotBePainted [
	"WRITER.md §W1, PDF 32000-1 §8.5.2: filling, stroking or clipping with an empty path, or one that does not start with a move or a rectangle, is misuse, not invalid content"
	<gtExample>
	| values empty noMove clip |
	values := GtPdfwValueExamples new.
	empty := values writerErrorOf: 
					[GtPdfwFillCommand
						path: (GtPdfwPath build: [:path | ])
						color: Color red
						rule: GtPdfwNonZeroRule new]
				equals: 'A path needs at least one segment'.
	noMove := 
			[GtPdfwStrokeCommand
				path: (GtPdfwPath build: [:path | path lineTo: 10 @ 10])
				color: Color red
				style: GtPdfwStrokeStyle default]
					on: GtPdfwWriterError
					do: [:anError | anError].
	self assert: (noMove messageText
				beginsWith: 'A path starts with a move or a rectangle').
	clip := 
			[GtPdfwClip path: (GtPdfwPath build: [:path | path close])
				rule: GtPdfwNonZeroRule new]
					on: GtPdfwWriterError
					do: [:anError | anError].
	self assert: (clip messageText
				beginsWith: 'A path starts with a move or a rectangle').
	self
		assert: (GtPdfwFillCommand
				path: (GtPdfwPath build: 
							[:path |
							path
								rectangle: (0 @ 0 extent: 5 @ 5);
								lineTo: 10 @ 10])
				color: Color red
				rule: GtPdfwNonZeroRule new) path
				segments size
		equals: 2.
	^noMove
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> rectanglePath [
	<gtExample>
	| path |
	path := GtPdfwPath rectangle: (72 @ 700 extent: 100 @ 50).
	self assert: path isRectangle.
	self assert: path description equals: 'rect 72 700 100 50'.
	self assert: path segments first description equals: '72 700 100 50 re'.
	self assert: path bounds equals: (72 @ 700 corner: 172 @ 750).
	^path
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesCommands [
	<gtExample>
	| commands |
	commands := self shapesScript commands.
	self assert: commands size equals: 16.
	self assert: (commands collect: [:each | each class name]) asArray
		equals: #(#GtPdfwBeginPageCommand #GtPdfwFillCommand #GtPdfwFillCommand #GtPdfwBeginGroupCommand #GtPdfwFillCommand #GtPdfwEndGroupCommand #GtPdfwFillCommand #GtPdfwBeginGroupCommand #GtPdfwFillCommand #GtPdfwEndGroupCommand #GtPdfwStrokeCommand #GtPdfwFillCommand #GtPdfwFillCommand #GtPdfwLinkCommand #GtPdfwDestinationCommand #GtPdfwEndPageCommand).
	self assert: (commands collect: [:each | each description]) asArray
		equals: #('begin page 595.2756 841.8898' 'fill rect 72 700 100 50 rgb 0 0 1' 'fill rect 200 700 100 50 rgb 0 0 1' 'group matrix 0.866 0.5 -0.5 0.866 300 300' 'fill rect 0 0 50 50 rgb 1 0 0' 'end group' 'fill rect 72 600 100 50 rgb 0 0 1' 'group matrix 1 0 0 1 0 0 clip rect 72 400 100 100' 'fill path 4 segments rgb 0 0 1' 'end group' 'stroke path 3 segments rgb 0 0 0 width 2 dash [6 3] 0' 'fill rect 300 600 100 100 rgb 1 0 0 alpha 0.498' 'fill rect 300 450 100 100 rgb 0 0 1' 'link 72 700 100 50 to destination "start"' 'destination "start" top 800' 'end page').
	self assert: (commands
				allSatisfy: [:each | each origin summary kind = 'Smalltalk']).
	^commands
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesCompact [
	<gtExample>
	| execution readable |
	execution := (GtPdfwExecution
				inMemorySource: self shapesScript commandSource
				mode: GtPdfwCompactMode new
				recording: GtPdfwRecordAll new)
				run;
				yourself.
	readable := self shapesExecution.
	self assert: (execution records first content asString lines
				noneSatisfy: [:each | each beginsWith: '%']).
	self assert: execution records first operators
		equals: readable records first operators.
	self
		assert: (execution bytes asString includesSubstring: '/Filter /FlateDecode').
	self assert: execution bytes
		equals: (self shapesScript pdfBytesIn: GtPdfwCompactMode new).
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesExecution [
	<gtExample>
	| execution |
	execution := self shapesScript execution.
	self assert: execution isFinished.
	self assert: execution pageCount equals: 1.
	self assert: execution records size equals: 1.
	self assert: execution documentRecords isEmpty.
	self
		assert: execution
		contentSize: 869
		md5: '3AC17546ACE2F52EE7566F580F23E547'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesPdf [
	<gtExample>
	| execution |
	execution := self shapesExecution.
	self
		assert: execution
		fileSize: 1814
		md5: '645B9CF5713C1BE3AFACF2F598E31E14'
		id: '27A9754318875C05C26BC2CA955F984B'.
	self assert: (self fileWriterOf: execution) xrefOffset equals: 1494.
	self
		assert: ((self fileWriterOf: execution) writtenEntries collect: 
					[:each |
					
					{each number.
					each kind.
					each offset.
					each md5String}])
				asArray
		equals: #(#(4 'Content' 15 '265FAE2E40E7ED51544CE91C3DF192EA') #(5 'ExtGState' 935 'D3E6FD34DB21B5F1D9CDD29794C02F26') #(6 'ExtGState' 983 'D4D293776495A4ECA45A08602693CF6A') #(7 'Annotation' 1027 '212995B9EC8731A033A8AC25DA673AD8') #(3 'Page' 1134 '2ADDB68F815C6416C2E4FD26D96134EB') #(2 'Pages' 1303 '19B7D269AC9DC0FB7179433B88F67163') #(8 'Names' 1360 '8659248D1317C2A4750C4FB142E62E10') #(1 'Catalog' 1419 '54B7653410509C5E50D30ECFC3FF4694')).
	self assert: (execution bytes asString lines
				includes: '<< /Type /Catalog /Pages 2 0 R /Names << /Dests 8 0 R >> >>').
	self assert: self shapesScript pdfBytes equals: execution bytes.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesRecords [
	<gtExample>
	| records |
	records := self shapesExecution records first commandRecords.
	self assert: (records collect: [:each | each index]) asArray
		equals: (1 to: 16) asArray.
	self
		assert: (records collect: 
					[:each |
					
					{each interval first.
					each interval last}])
				asArray
		equals: #(#(1 0) #(1 66) #(67 125) #(126 205) #(206 263) #(264 279) #(280 336) #(337 414) #(415 482) #(483 499) #(500 619) #(620 710) #(711 789) #(790 836) #(837 869) #(870 869)).
	self assert: (records collect: [:each | ' ' join: each operators]) asArray
		equals: #('' 'rg re f' 're f' 'q cm' 'rg re f' 'Q' 're f' 'q re W n' 'm l l h f' 'Q' 'w d m l c S' 'gs rg re f' 'gs rg re f' '' '' '').
	self
		assert: ((records first: 15) allSatisfy: [:each | each objects isEmpty]).
	self assert: records last objectNumbersAndKinds
		equals: #(#(4 'Content') #(5 'ExtGState') #(6 'ExtGState') #(7 'Annotation') #(3 'Page')).
	self assert: (' ' join: records first contentRecord operators)
		equals: 'rg re f re f q cm rg re f Q re f q re W n m l l h f Q w d m l c S gs rg re f gs rg re f'.
	^records
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesScript [
	<gtExample>
	| script |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page
				fillColor: Color blue;
				fillRectangle: (72 @ 700 extent: 100 @ 50);
				fillRectangle: (200 @ 700 extent: 100 @ 50);
				transform: (GtPdfwMatrix rotation: 30)
							* (GtPdfwMatrix translation: 300 @ 300)
					do: 
						[:group |
						group
							fillColor: Color red;
							fillRectangle: (0 @ 0 extent: 50 @ 50)];
				fillRectangle: (72 @ 600 extent: 100 @ 50);
				clip: (72 @ 400 extent: 100 @ 100)
					do: 
						[:group |
						group fillPath: 
								[:path |
								path
									moveTo: 50 @ 380;
									lineTo: 250 @ 380;
									lineTo: 150 @ 580;
									close]];
				lineWidth: 2;
				dash: (GtPdfwDash lengths: #(6 3) phase: 0);
				strokePath: 
						[:path |
						path
							moveTo: 72 @ 350;
							lineTo: 300 @ 350;
							curveTo: 400 @ 250
								via: 320 @ 350
								and: 400 @ 300];
				fillColor: (Color red alpha: 0.5);
				fillRectangle: (300 @ 600 extent: 100 @ 100);
				fillColor: Color blue;
				fillRectangle: (300 @ 450 extent: 100 @ 100);
				link: (72 @ 700 extent: 100 @ 50) toDestination: 'start';
				destination: 'start' top: 800].
	^script
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesStateTracker [
	<gtExample>
	| execution records operatorsOf |
	execution := self shapesExecution.
	records := execution records first commandRecords.
	operatorsOf := [:index | (records at: index) operators].
	self assert: ((operatorsOf value: 2) includes: 'rg').
	self assert: ((operatorsOf value: 3) includes: 'rg') not.
	self assert: ((operatorsOf value: 5) includes: 'rg').
	self assert: ((operatorsOf value: 7) includes: 'rg') not.
	self assert: ((operatorsOf value: 9) includes: 'rg') not.
	self assert: (#('RG' 'J' 'j')
				noneSatisfy: [:each | (operatorsOf value: 11) includes: each]).
	self assert: ((records at: 12) bytes asString lines first: 3) allButFirst
		equals: #('/GS1 gs' '1 0 0 rg').
	self assert: ((records at: 13) bytes asString lines first: 3) allButFirst
		equals: #('/GS2 gs' '0 0 1 rg').
	self assert: (execution bytes asString lines
				includes: '<< /Type /ExtGState /ca 1 >>').
	GtPdfwFileWriterExamples assert: execution object: 6 md5: 'D4D293776495A4ECA45A08602693CF6A'.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesToFile [
	<gtExample>
	| file execution |
	file := FileLocator temp / 'gtpdfw' / 'shapes.pdf'.
	file ensureDelete.
	execution := self shapesScript writeTo: file.
	self assert: file exists.
	self assert: (file parent / 'shapes.pdf.part') exists not.
	self assert: (file binaryReadStreamDo: [:aStream | aStream upToEnd])
		equals: (self shapesScript pdfBytesIn: GtPdfwCompactMode new).
	self assert: execution isFinished.
	self assert: execution records isEmpty.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> shapesWithMutool [
	<gtExample>
	^GtPdfwOracle assertedCheckWithMutoolOf: self shapesExecution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> sourceEndsInsidePage [
	<gtExample>
	| error |
	error := self
				errorOf: {GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4}.
	self assert: error reason equals: 'the source ended while a page is open'.
	^error
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> strokeAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						lineWidth: 2;
						dash: (GtPdfwDash lengths: #(6 3) phase: 0);
						strokePath: 
								[:path |
								path
									moveTo: 72 @ 350;
									lineTo: 300 @ 350;
									curveTo: 400 @ 250
										via: 320 @ 350
										and: 400 @ 300]].
	self assert: (self aloneCommandDescription: execution)
		equals: 'stroke path 3 segments rgb 0 0 0 width 2 dash [6 3] 0'.
	self
		assert: execution
		contentSize: 119
		md5: '9617CF676B15D413BF9B03216CF327C0'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 644
		md5: 'AF1D95A122B9AD9EAB3EB533F8CA9D39'
		id: 'E59B1C503C65FDF42223F514E09A756F'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> strokeDescriptionWithEveryPart [
	<gtExample>
	| command |
	command := GtPdfwStrokeCommand
				path: (GtPdfwPath rectangle: (0 @ 0 extent: 10 @ 10))
				color: (Color red alpha: 0.5)
				style: (GtPdfwStrokeStyle
						width: 1 / 2
						cap: GtPdfwSquareCap new
						join: GtPdfwRoundJoin new
						dash: (GtPdfwDash lengths: #(1 2) phase: 1 / 2)).
	self assert: command description
		equals: 'stroke rect 0 0 10 10 rgb 1 0 0 width 0.5 alpha 0.498 cap square join round dash [1 2] 0.5'.
	self assert: command bounds
		equals: ((-1 / 4) @ (-1 / 4) corner: (41 / 4) @ (41 / 4)).
	^command
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> strokeRoundAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						strokeColor: Color red;
						lineWidth: 0.5;
						lineCap: GtPdfwRoundCap new;
						lineJoin: GtPdfwBevelJoin new;
						strokeRectangle: (10 @ 10 extent: 20 @ 30)].
	self assert: (self aloneCommandDescription: execution)
		equals: 'stroke rect 10 10 20 30 rgb 1 0 0 width 0.5 cap round join bevel'.
	self assert: execution records first content asString
		equals: (String lf
				join: #('% 2 stroke rect 10 10 20 30 rgb 1 0 0 width 0.5 cap round join bevel' '1 0 0 RG' '0.5 w' '1 J' '2 j' '10 10 20 30 re' 'S' '')).
	self
		assert: execution
		contentSize: 109
		md5: '771189BF0C82ACC0183609AA8EB58905'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 634
		md5: '4FA84F0EDA9F6F0C7E22E1839BCE418C'
		id: '3B406225D25D8847FF026CDF3DA94585'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> transformGroupAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page transform: (GtPdfwMatrix rotation: 30)
								* (GtPdfwMatrix translation: 300 @ 300)
						do: [:group | ]].
	self assert: ((execution records first commandRecords copyFrom: 2 to: 3)
				collect: [:each | each command description])
		equals: #('group matrix 0.866 0.5 -0.5 0.866 300 300' 'end group').
	self
		assert: execution
		contentSize: 96
		md5: '60D93A4091CAB077DB2A88B7DC670891'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 620
		md5: '430E88710C9233705DF5AFF3005308D7'
		id: '57D8C68A7B41D6328A1647405B741BA6'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> translucentFillAlone [
	<gtExample>
	| execution |
	execution := self executionOfPage: 
					[:page |
					page
						fillColor: (Color red alpha: 0.5);
						fillRectangle: (300 @ 600 extent: 100 @ 100)].
	self assert: (self aloneCommandDescription: execution)
		equals: 'fill rect 300 600 100 100 rgb 1 0 0 alpha 0.498'.
	self
		assert: execution
		contentSize: 90
		md5: '79F9FA580B157ED83337C1CE34A57395'.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'ExtGState') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self
		assert: execution
		fileSize: 710
		md5: '0B3927945905BBD6E96E3EF6BAA94000'
		id: '73CE0EC3CA35AE37C9E370108FEE829E'.
	GtPdfwFileWriterExamples assert: execution object: 5 md5: 'D3E6FD34DB21B5F1D9CDD29794C02F26'.
	GtPdfwFileWriterExamples assert: execution object: 3 md5: 'DE7F8AC9C7789E021158C4E334F79950'.
	self assertNoProblems: execution.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwDrawingExamples >> valuesKeepACopyOfTheCallersArray [
	"WRITER.md §W1: a command never changes after it is created, also when the caller changes the Array it passed"
	<gtExample>
	| lengths dash commands form source |
	lengths := Array with: 6 with: 3.
	dash := GtPdfwDash lengths: lengths phase: 0.
	commands := Array with: (GtPdfwFillCommand
						path: (GtPdfwPath rectangle: (0 @ 0 extent: 10 @ 10))
						color: Color red
						rule: GtPdfwNonZeroRule new).
	form := GtPdfwForm bounds: (0 @ 0 extent: 10 @ 10) commands: commands.
	source := GtPdfwListCommandSource commands: commands.
	lengths at: 1 put: 99.
	commands at: 1 put: GtPdfwEndPageCommand new.
	self assert: dash lengths equals: #(6 3).
	self assert: form commands first class equals: GtPdfwFillCommand.
	self assert: source next class equals: GtPdfwFillCommand.
	^dash
]
