"
I show the outline, page labels, document information and deferred pages.
"
Class {
	#name : 'GtPdfwNavigationExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'support' }
GtPdfwNavigationExamples >> commandErrorOf: aScript [
	^
	[aScript execution.
	self assert: false description: 'a GtPdfwCommandError was expected']
			on: GtPdfwCommandError
			do: [:anError | anError]
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> deferredPages [
	"EXPECTED-FACTS W4.5"
	<gtExample>
	| execution record |
	execution := self deferredPagesScript execution.
	self assert: execution pageCount equals: 3.
	self assert: (execution records collect: [:each | each pageIndex]) asArray
		equals: #(2 3 1).
	record := execution records last.
	self assert: record content size equals: 322.
	self assert: (self md5Of: record content)
		equals: '3FAB13C2E79935CCEEE00D3ADDE9D600'.
	self
		assert: (record commandRecords collect: 
					[:each |
					
					{each index.
					each command description.
					each intervalText.
					each operators asArray.
					each objectsText}])
				asArray
		equals: 
			{
			{10.
			'resume deferred page 1'.
			'1 to: 0'.
			#().
			''}.

			{11.
			'text "alpha 1" SourceSansPro-Regular 12 at 72 700'.
			'1 to: 123'.
			#('BT' 'Tf' 'Tm' 'Tj' 'ET').
			''}.

			{12.
			'link 72 696 60 14 to destination "alpha"'.
			'124 to: 169'.
			#().
			''}.

			{13.
			'text "beta 2" SourceSansPro-Regular 12 at 72 680'.
			'170 to: 277'.
			#('BT' 'Tm' 'Tj' 'ET').
			''}.

			{14.
			'link 72 676 60 14 to destination "beta"'.
			'278 to: 322'.
			#().
			''}.

			{15.
			'end page'.
			'323 to: 322'.
			#().
			'5 Content, 16 Annotation, 17 Annotation, 6 AnnotationArray, 4 Resources'}}.
	self
		assert: (execution documentRecords collect: 
					[:each |
					
					{each index.
					each command description.
					each objectsText}])
				asArray
		equals: #(#(1 'page label lower roman' '') #(2 'deferred pages 1' '3 Page') #(3 'page label decimal' '')).
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(3 'Page') #(8 'Content') #(7 'Page') #(10 'Content') #(9 'Page') #(5 'Content') #(16 'Annotation') #(17 'Annotation') #(6 'AnnotationArray') #(4 'Resources') #(11 'Font') #(12 'CIDFont') #(13 'FontDescriptor') #(14 'FontFile') #(15 'ToUnicode') #(2 'Pages') #(18 'Names') #(1 'Catalog')).
	GtPdfwFileWriterExamples assert: execution object: 3 md5: 'D19E7273FAB35CCB09316681CA40D07E'.
	GtPdfwFileWriterExamples assert: execution object: 16 md5: 'A2012EFCE53EE7CF7DE8DCEDBEB150B9'.
	GtPdfwFileWriterExamples assert: execution object: 17 md5: '95AD396670BF82CF4A5B6E3D7784F17A'.
	GtPdfwFileWriterExamples assert: execution object: 6 md5: '8C65C277582846BC0FF56FE213591A6E'.
	GtPdfwFileWriterExamples assert: execution object: 4 md5: '948481F6F198604382074022981FF04A'.
	GtPdfwFileWriterExamples assert: execution object: 1 md5: '2557ABE732B15A7E39A180D31C8B12A1'.
	self assert: (self objectBytesOf: 2 in: execution)
		equals: '2 0 obj
<< /Type /Pages /Kids [3 0 R 7 0 R 9 0 R] /Count 3 >>
endobj
'
				withUnixLineEndings.
	self assert: execution problems isEmpty.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> deferredPagesInsidePage [
	"WRITER.md §W6.2: deferred pages are valid only outside a page"
	<gtExample>
	| error |
	error := self
				commandErrorOf: (GtPdfwScript commands: 
							{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
							GtPdfwDeferredPagesCommand
								count: 1
								size: GtPdfwPageSize a4
								content: GtPdfwExamplesDeferredContent new.
							GtPdfwEndPageCommand new}).
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason equals: 'inside a page'.
	self assert: error command description equals: 'deferred pages 1'.
	^error
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> deferredPagesOnValidatingTarget [
	"WRITER.md §W5.10: a validating target answers GtPdfwNoDeferredContext, page index 0 and empty labels"
	<gtExample>
	| execution |
	execution := GtPdfwExecution
				source: self deferredPagesScript commandSource
				target: GtPdfwValidatingTarget new
				recording: GtPdfwRecordAll new.
	execution run.
	self assert: execution pageCount equals: 3.
	self assert: (execution records collect: [:each | each pageIndex]) asArray
		equals: #(2 3 1).
	self
		assert: (execution records last commandRecords
				collect: [:each | each command description]) asArray
		equals: #('resume deferred page 1' 'text "alpha " SourceSansPro-Regular 12 at 72 700' 'link 72 696 60 14 to destination "alpha"' 'text "beta " SourceSansPro-Regular 12 at 72 680' 'link 72 676 60 14 to destination "beta"' 'end page').
	self assert: execution bytes isEmpty.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> deferredPagesScript [
	"EXPECTED-FACTS W4.5: a deferred page whose content names the labels of the pages of two destinations"
	<gtExample>
	| script |
	script := GtPdfwScript new.
	script pageLabel: GtPdfwLowerRomanLabel new.
	script add: (GtPdfwDeferredPagesCommand
				count: 1
				size: GtPdfwPageSize a4
				content: GtPdfwExamplesDeferredContent new).
	script pageLabel: GtPdfwDecimalLabel new.
	script page: GtPdfwPageSize a4
		do: [:page | page destination: 'alpha' top: 800].
	script page: GtPdfwPageSize a4
		do: [:page | page destination: 'beta' top: 800].
	self
		assert: ((script commands first: 3) collect: [:each | each description])
		equals: #('page label lower roman' 'deferred pages 1' 'page label decimal').
	^script
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> deferredPagesStepByStep [
	"WRITER.md §W6.6: after the source, the commands of the deferred pages are steps with the next indexes"
	<gtExample>
	| execution |
	execution := GtPdfwExecution
				inMemorySource: self deferredPagesScript commandSource
				mode: GtPdfwReadableMode new
				recording: GtPdfwRecordAll new.
	execution runTo: 9.
	self assert: execution nextIndex equals: 10.
	self assert: execution nextCommand description
		equals: 'resume deferred page 1'.
	self assert: execution isFinished not.
	execution step.
	self assert: execution currentPageIndex equals: 1.
	self assert: execution nextCommand description
		equals: 'text "alpha 1" SourceSansPro-Regular 12 at 72 700'.
	execution runToEndOfPage.
	self assert: execution currentCommand description equals: 'end page'.
	self assert: execution nextIndex equals: 16.
	self assert: execution isFinished.
	self assert: execution nextCommand class equals: GtPdfwNoCommand.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> deferredPagesWithMutool [
	"Oracle check 5 with mutool on the document with a deferred page; without mutool it answers not run"
	<gtExample>
	^GtPdfwOracle assertedCheckWithMutoolOf: self deferredPages
]

{ #category : 'support' }
GtPdfwNavigationExamples >> emptyPagesScript: anInteger [
	| script |
	script := GtPdfwScript new.
	anInteger timesRepeat: [script page: GtPdfwPageSize a4 do: [:page | ]].
	^script
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> everyEntryInformation [
	"WRITER.md §W5.9: an information with every entry, described in the order Title, Author, Subject, Keywords, CreationDate"
	<gtExample>
	| information |
	information := ((((GtPdfwDocumentInformation new
				withKeywords: 'pdf, writer') withCreationDate: (DateAndTime
							year: 2026
							month: 12
							day: 4
							hour: 9
							minute: 5
							second: 7
							offset: (Duration minutes: 90)))
				withAuthor: 'Ann') withSubject: 'Tests')
				withTitle: 'Grüße'.
	self assert: information description
		equals: 'information "Gr\' , 'u00FC\'
				, 'u00DFe" author "Ann" subject "Tests" keywords "pdf, writer" creationdate "D:20261204090507+01''30"'.
	^information
]

{ #category : 'support' }
GtPdfwNavigationExamples >> fileWriterOf: anExecution [
	^anExecution target documentWriter fileWriter
]

{ #category : 'support' }
GtPdfwNavigationExamples >> infoObjectIn: anExecution [
	^(self objectBytesOf: 5 in: anExecution)
		copyReplaceAll: (String with: (Character value: 10))
		with: ' '
]

{ #category : 'support' }
GtPdfwNavigationExamples >> infoObjectOf: anInformation [
	| script |
	script := GtPdfwScript new.
	script information: anInformation.
	script page: GtPdfwPageSize a4 do: [:page | ].
	^self infoObjectIn: script execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> information [
	"EXPECTED-FACTS W4.6"
	<gtExample>
	| script execution lines |
	script := GtPdfwScript new.
	script title: 'Shapes and text'.
	script page: GtPdfwPageSize a4 do: [:page | ].
	self assert: (script commands collect: [:each | each description])
		equals: #('information "Shapes and text"' 'begin page 595.2756 841.8898' 'end page').
	execution := script execution.
	GtPdfwFileWriterExamples assert: execution
		hasObjects: #(#(4 'Content' 15 'D6D101BFEDDC299F152EDA8CAAF4C9AD') #(3 'Page' 64 'EE051CC658A7196FB395088CD81FBD3C') #(2 'Pages' 178 '19B7D269AC9DC0FB7179433B88F67163') #(5 'Info' 235 '789BDF4A09B8EAF6B147072F2325503D') #(1 'Catalog' 300 '1F4FAAD23195E75198D65B00D9F478F7')).
	GtPdfwFileWriterExamples
		assert: execution
		fileSize: 620
		md5: '0B891D062EE6BD3C314D8D57F8C03E00'
		id: 'CF2A4F755D527CD7006A2016D3480259'
		startxref: 349.
	lines := execution bytes asString lines.
	self assert: (lines at: lines size - 3)
		equals: '<< /Size 6 /Root 1 0 R /Info 5 0 R /ID [<CF2A4F755D527CD7006A2016D3480259> <CF2A4F755D527CD7006A2016D3480259>] >>'.
	self assert: execution documentRecords first command description
		equals: 'information "Shapes and text"'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> informationWithEveryEntry [
	"WRITER.md §W5.9: Title, Author, Subject, Keywords, CreationDate in this order, then /Producer; text strings by §W4.2 rule 6"
	<gtExample>
	| script execution |
	script := GtPdfwScript new.
	script information: self everyEntryInformation.
	script page: GtPdfwPageSize a4 do: [:page | ].
	execution := script execution.
	self assert: (self infoObjectIn: execution)
		equals: '5 0 obj << /Title (\376\377\000G\000r\000\374\000\337\000e) /Author (Ann) /Subject (Tests) /Keywords (pdf, writer) /CreationDate (D:20261204090507+01''30) /Producer (GtPdfw) >> endobj '.
	self
		assert: (GtPdfwDocumentInformation pdfDateOf: (DateAndTime
						year: 2026
						month: 1
						day: 2
						hour: 3
						minute: 4
						second: 5
						offset: Duration zero))
		equals: 'D:20260102030405Z'.
	self
		assert: (GtPdfwDocumentInformation pdfDateOf: (DateAndTime
						year: 2026
						month: 1
						day: 2
						hour: 3
						minute: 4
						second: 5
						offset: (Duration minutes: -300)))
		equals: 'D:20260102030405-05''00'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> informationWithOtherProducer [
	"WRITER.md §W5.9: the producer can be changed or left out; it is not part of the description"
	<gtExample>
	| other without |
	other := (GtPdfwDocumentInformation title: 'Report')
				withProducer: 'Glamorous Toolkit'.
	self assert: other description equals: 'information "Report"'.
	self assert: (self infoObjectOf: other)
		equals: '5 0 obj << /Title (Report) /Producer (Glamorous Toolkit) >> endobj '.
	without := (GtPdfwDocumentInformation title: 'Report') withoutProducer.
	self assert: (self infoObjectOf: without)
		equals: '5 0 obj << /Title (Report) >> endobj '.
	self assert: (self infoObjectOf: without withoutProducer)
		equals: '5 0 obj << /Title (Report) >> endobj '.
	^other
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> labelsWithoutLabelCommands [
	"WRITER.md §W5, §W5.8: without label commands a page's label is its number and there is no /PageLabels"
	<gtExample>
	| execution writer |
	execution := (self emptyPagesScript: 3) execution.
	writer := execution target documentWriter.
	self
		assert: ((1 to: 3) collect: [:each | writer labelTextOfPageIndex: each])
		equals: #('1' '2' '3').
	self assert: (self objectBytesOf: 1 in: execution)
		equals: '1 0 obj
<< /Type /Catalog /Pages 2 0 R >>
endobj
'
				withUnixLineEndings.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> lastInformationWins [
	"WRITER.md §W6.2: information commands are valid anywhere; the last one wins and writes nothing in the content"
	<gtExample>
	| script execution |
	script := GtPdfwScript new.
	script title: 'First'.
	script page: GtPdfwPageSize a4 do: [:page | script title: 'Second'].
	execution := script execution.
	self assert: execution target documentWriter information title
		equals: 'Second'.
	self assert: execution records first content isEmpty.
	self assert: (execution records first commandRecords
				collect: [:each | each command description])
		equals: #('begin page 595.2756 841.8898' 'information "Second"' 'end page').
	self assert: (self objectBytesOf: 5 in: execution)
		equals: '5 0 obj
<< /Title (Second) /Producer (GtPdfw) >>
endobj
'
				withUnixLineEndings.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwNavigationExamples >> md5Of: aByteArray [
	^(MD5 hashMessage: aByteArray) hex asUppercase
]

{ #category : 'support' }
GtPdfwNavigationExamples >> objectBytesOf: aNumber in: anExecution [
	"The bytes of an object, from its number to the LF after endobj, read back from the file"
	| fileWriter entries entry index stop |
	fileWriter := self fileWriterOf: anExecution.
	entries := fileWriter writtenEntries.
	entry := entries detect: [:each | each number = aNumber].
	index := entries indexOf: entry.
	stop := index < entries size
				ifTrue: [(entries at: index + 1) offset]
				ifFalse: [fileWriter xrefOffset].
	^(anExecution bytes copyFrom: entry offset + 1 to: stop) asString
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> outlineToAnUndefinedDestination [
	"WRITER.md §W1, §W5.6: an outline item whose destination is never defined is kept, with the problem GtPdfwUndefinedDestination, as for a link"
	<gtExample>
	| script execution |
	script := self emptyPagesScript: 1.
	script outline: 'Nowhere' level: 1 destination: 'missing'.
	execution := script execution.
	self
		assert: (execution problems collect: [:each | each description]) asArray
		equals: #('Destination "missing" is linked to but never defined').
	self assert: execution problems first class
		equals: GtPdfwUndefinedDestination.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> outlineWithSkippedLevel [
	"WRITER.md §W5.7: a skipped level attaches to the last available ancestor; an item before any level-1 item is a root"
	<gtExample>
	| script execution outline |
	script := GtPdfwScript new.
	script outline: 'Deep first' level: 3 destination: 'a'.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page
				destination: 'a' top: 800;
				destination: 'b' top: 700;
				destination: 'c' top: 600].
	script outline: 'One' level: 1 destination: 'b'.
	script outline: 'Three under one' level: 3 destination: 'c'.
	execution := script execution.
	outline := execution target documentWriter outline.
	self assert: (outline roots collect: [:each | each title])
		equals: #('Deep first' 'One').
	self assert: (outline roots second children collect: [:each | each title])
		equals: #('Three under one').
	self assert: outline visibleCount equals: 3.
	self assert: outline itemCount equals: 3.
	self assert: execution documentRecords first command description
		equals: 'outline 3 "Deep first" to "a"'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> pageLabelInsidePage [
	"WRITER.md §W6.2: a page label is valid only outside a page"
	<gtExample>
	| script error |
	script := GtPdfwScript commands: 
					{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
					GtPdfwPageLabelCommand label: GtPdfwDecimalLabel new.
					GtPdfwEndPageCommand new}.
	error := self commandErrorOf: script.
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason equals: 'inside a page'.
	self assert: error command class equals: GtPdfwPageLabelCommand.
	^error
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> pageLabelStartingBelowOne [
	"PDF 32000-1 Table 159: a page label starts at 1 or more"
	<gtExample>
	| error |
	error := [GtPdfwDecimalLabel start: 0] on: GtPdfwWriterError
				do: [:anError | anError].
	self assert: error messageText
		equals: 'A page label starts at 1 or more, not 0'.
	self assert: (GtPdfwLowerRomanLabel start: 1) start equals: 1.
	^error
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> pageLabelWithPrefixAndStart [
	"EXPECTED-FACTS W4.2: a label that starts after page index 0"
	<gtExample>
	| script execution writer |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4 do: [:page | ].
	script pageLabel: (GtPdfwLowerRomanLabel prefix: 'A-' start: 3).
	2 timesRepeat: [script page: GtPdfwPageSize a4 do: [:page | ]].
	self assert: (script commands at: 3) description
		equals: 'page label lower roman prefix "A-" start 3'.
	execution := script execution.
	writer := execution target documentWriter.
	self
		assert: ((1 to: 3) collect: [:each | writer labelTextOfPageIndex: each])
		equals: #('1' 'A-iii' 'A-iv').
	self assert: (self objectBytesOf: 1 in: execution)
		equals: '1 0 obj
<< /Type /Catalog /Pages 2 0 R /PageLabels << /Nums [0 << /S /D >> 1 << /S /r /P (A-) /St 3 >>] >> >>
endobj
'
				withUnixLineEndings.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> pageLabels [
	"EXPECTED-FACTS W4.2"
	<gtExample>
	| script execution writer |
	script := GtPdfwScript new.
	script pageLabel: GtPdfwLowerRomanLabel new.
	2 timesRepeat: [script page: GtPdfwPageSize a4 do: [:page | ]].
	script pageLabel: GtPdfwDecimalLabel new.
	2 timesRepeat: [script page: GtPdfwPageSize a4 do: [:page | ]].
	self assert: (script commands collect: [:each | each description])
		equals: #('page label lower roman' 'begin page 595.2756 841.8898' 'end page' 'begin page 595.2756 841.8898' 'end page' 'page label decimal' 'begin page 595.2756 841.8898' 'end page' 'begin page 595.2756 841.8898' 'end page').
	execution := script execution.
	writer := execution target documentWriter.
	self
		assert: ((1 to: 4) collect: [:each | writer labelTextOfPageIndex: each])
		equals: #('i' 'ii' '1' '2').
	self assert: (self objectBytesOf: 1 in: execution)
		equals: '1 0 obj
<< /Type /Catalog /Pages 2 0 R /PageLabels << /Nums [0 << /S /r >> 2 << /S /D >>] >> >>
endobj
'
				withUnixLineEndings.
	GtPdfwFileWriterExamples assert: execution
		hasObjects: #(#(4 'Content' 15 'D6D101BFEDDC299F152EDA8CAAF4C9AD') #(3 'Page' 64 'EE051CC658A7196FB395088CD81FBD3C') #(6 'Content' 178 'F3BEB3F2E96797FA2ECD5A66D3012C0C') #(5 'Page' 227 'C7BE84C4CB800CCE1A89613E396B8B65') #(8 'Content' 341 'AB34612E215D87420CAD0D64689C1600') #(7 'Page' 390 '09360182F67BCCCF192D2396E5FF19F2') #(10 'Content' 504 'DA1F227A48001F8A7D1D6FD2A66CAEBD') #(9 'Page' 554 'DE76C0DADB40FDF064B60A91C4085305') #(2 'Pages' 669 '047C17686323F2C6AD50E4C28277047E') #(1 'Catalog' 744 '2890697239E089AB45AB41E7FEDFA880')).
	GtPdfwFileWriterExamples
		assert: execution
		fileSize: 1208
		md5: 'A5EE7546D0AE7747B7EF0AE2DC1A7DEB'
		id: '6708D7F20FC4A244617516DCD8E258DE'
		startxref: 847.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> resumeDeferredPageBeforeFinish [
	"WRITER.md §W6.2: a resume deferred page command is valid only at finish, so one placed in the source is an error"
	<gtExample>
	| error |
	error := self
				commandErrorOf: (GtPdfwScript commands: 
							{GtPdfwDeferredPagesCommand
								count: 1
								size: GtPdfwPageSize a4
								content: GtPdfwExamplesDeferredContent new.
							GtPdfwResumeDeferredPageCommand pageIndex: 1.
							GtPdfwEndPageCommand new}).
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason
		equals: 'deferred pages are resumed only at finish'.
	self assert: error command description equals: 'resume deferred page 1'.
	^error
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> resumedDeferredPagesNameTheirPageIndex [
	"WRITER.md §W5.10: a resume deferred page command names the page's index in the document, here pages 1 and 3 of two deferred-pages commands"
	<gtExample>
	| execution resumed |
	execution := (GtPdfwScript commands: 
					{GtPdfwDeferredPagesCommand
						count: 1
						size: GtPdfwPageSize a4
						content: GtPdfwExamplesDeferredContent new.
					GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
					GtPdfwEndPageCommand new.
					GtPdfwDeferredPagesCommand
						count: 1
						size: GtPdfwPageSize a4
						content: GtPdfwExamplesDeferredContent new})
				execution.
	execution run.
	resumed := (execution records flatCollect: [:each | each commandRecords])
				select: [:each | each command class = GtPdfwResumeDeferredPageCommand].
	self assert: (resumed collect: [:each | each command pageIndex]) asArray
		equals: #(1 3).
	self assert: resumed last command description
		equals: 'resume deferred page 3'.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> secondLabelForTheSamePage [
	"WRITER.md §W5.8: a second label for the same page replaces the first"
	<gtExample>
	| script execution writer |
	script := GtPdfwScript new.
	script pageLabel: GtPdfwLowerRomanLabel new.
	script pageLabel: (GtPdfwDecimalLabel start: 7).
	2 timesRepeat: [script page: GtPdfwPageSize a4 do: [:page | ]].
	execution := script execution.
	writer := execution target documentWriter.
	self assert: writer labels size equals: 1.
	self
		assert: ((1 to: 2) collect: [:each | writer labelTextOfPageIndex: each])
		equals: #('7' '8').
	self assert: (self objectBytesOf: 1 in: execution)
		equals: '1 0 obj
<< /Type /Catalog /Pages 2 0 R /PageLabels << /Nums [0 << /S /D /St 7 >>] >> >>
endobj
'
				withUnixLineEndings.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> threeLevelOutline [
	"EXPECTED-FACTS W4.1"
	<gtExample>
	| execution outline |
	execution := self threeLevelOutlineScript execution.
	outline := execution target documentWriter outline.
	self assert: outline visibleCount equals: 4.
	self assert: (outline roots collect: [:each | each title])
		equals: #('Chapter 1' 'Chapter 2').
	self assert: (outline roots first children collect: [:each | each title])
		equals: #('Section 1.1' 'Section 1.2').
	self assert: (self objectBytesOf: 5 in: execution)
		equals: '5 0 obj
<< /Type /Outlines /First 6 0 R /Last 10 0 R /Count 4 >>
endobj
'
				withUnixLineEndings.
	self assert: (self objectBytesOf: 7 in: execution)
		equals: '7 0 obj
<<
/Title (Section 1.1)
/Parent 6 0 R
/Next 9 0 R
/First 8 0 R
/Last 8 0 R
/Count -1
/Dest (s11)
>>
endobj
'
				withUnixLineEndings.
	GtPdfwFileWriterExamples assert: execution
		hasObjects: #(#(4 'Content' 15 'CC33F43A8C4FEECF43B57DAD4BBDFB8D') #(3 'Page' 217 'EE051CC658A7196FB395088CD81FBD3C') #(2 'Pages' 331 '19B7D269AC9DC0FB7179433B88F67163') #(5 'Outlines' 388 '96CDB3CD0C469463C167A7C8F1651259') #(6 'OutlineItem' 460 '76E89E28EDB511BF71E6B06B801AB180') #(7 'OutlineItem' 573 '0230376F9EE974BDA770A71A4849BDFF') #(8 'OutlineItem' 688 'FC69FEC7E51F487614BF490DC913E84B') #(9 'OutlineItem' 759 'A2C8A35FF33D40CDCC5DE13A1203FE2C') #(10 'OutlineItem' 839 '8EA7BFE75760C16AA9B47333FD835625') #(11 'Names' 918 '877FCA2105E3BCFAC9EB3471CD8101E7') #(1 'Catalog' 1085 'BE51BEF22CD5134FDC9399759F9E8BAB')).
	GtPdfwFileWriterExamples
		assert: execution
		fileSize: 1582
		md5: 'AE875E40F24D55EEF800C204A88E6051'
		id: 'A297E17C5BEEA99A91CEC2F589436920'
		startxref: 1200.
	self assert: (execution documentRecords collect: [:each | each index])
		equals: #(8 9 10 11 12).
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> threeLevelOutlineScript [
	<gtExample>
	| script |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page
				destination: 'ch1' top: 800;
				destination: 's11' top: 700;
				destination: 's111' top: 600;
				destination: 's12' top: 500;
				destination: 'ch2' top: 400].
	script outline: 'Chapter 1' level: 1 destination: 'ch1'.
	script outline: 'Section 1.1' level: 2 destination: 's11'.
	script outline: 'Section 1.1.1' level: 3 destination: 's111'.
	script outline: 'Section 1.2' level: 2 destination: 's12'.
	script outline: 'Chapter 2' level: 1 destination: 'ch2'.
	self assert: (script commands last: 5) first description
		equals: 'outline 1 "Chapter 1" to "ch1"'.
	^script
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> threeLevelOutlineWithMutool [
	"Oracle check 5 with mutool on the outline document; without mutool it answers not run"
	<gtExample>
	^GtPdfwOracle assertedCheckWithMutoolOf: self threeLevelOutline
]

{ #category : 'examples' }
GtPdfwNavigationExamples >> twoDeferredPages [
	"WRITER.md §W4.5 item 5: per deferred page, page object, resources, content and annotation array are reserved, and the page object written at once"
	<gtExample>
	| script execution |
	script := GtPdfwScript new.
	script add: (GtPdfwDeferredPagesCommand
				count: 2
				size: GtPdfwPageSize letter
				content: GtPdfwExamplesDeferredContent new).
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page
				destination: 'alpha' top: 800;
				destination: 'beta' top: 700].
	execution := script execution.
	self assert: execution pageCount equals: 3.
	self assert: (execution records collect: [:each | each pageIndex]) asArray
		equals: #(3 1 2).
	self
		assert: (execution records allButFirst
				collect: [:each | each commandRecords first command description]) asArray
		equals: #('resume deferred page 1' 'resume deferred page 2').
	self
		assert: (((self fileWriterOf: execution) writtenEntries first: 2) collect: 
					[:each |
					
					{each number.
					each kind}])
				asArray
		equals: #(#(3 'Page') #(7 'Page')).
	self assert: execution documentRecords first objectsText
		equals: '3 Page, 7 Page'.
	self
		assert: execution records second commandRecords second command description
		equals: 'text "alpha 3" SourceSansPro-Regular 12 at 72 700'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]
