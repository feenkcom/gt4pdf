"
I show how a PDF is written: page previews drawn headless, the player and its step back, the PDF of the current page, the inspection that maps operations to commands, and the geometry check against mutool.
"
Class {
	#name : 'GtPdfwPlayerExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'support' }
GtPdfwPlayerExamples >> assertEveryOperationMapsToItsCommand: anInspection [
	anInspection commandRecords do: 
			[:each |
			self
				assert: ((anInspection operationsOf: each)
						collect: [:operation | operation name asString]) asArray
				equals: each operators asArray]
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> compactShapesInspection [
	"WRITER.md §W10.4: without comment lines (compact mode) each operation still lies inside the bytes of its own command"
	<gtExample>
	| inspection |
	inspection := GtPdfwDrawingExamples new shapesCompact inspection.
	self assert: inspection operations size equals: 37.
	self assert: inspection unmappedOperations isEmpty.
	self assertEveryOperationMapsToItsCommand: inspection.
	^inspection
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> executionPreviewHighlightsTheNextCommand [
	<gtExample>
	| execution preview |
	execution := GtPdfwExecutionExamples new unstartedShapesExecution.
	execution runTo: 4.
	preview := execution currentPageRecord
				previewHighlighting: execution nextCommand.
	self assert: preview commands size equals: 3.
	self assert: preview highlight command == execution nextCommand.
	self assert: preview highlight matrix
		equals: (GtPdfwMatrix rotation: 30) * (GtPdfwMatrix translation: 300 @ 300).
	self formOf: preview asElement.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> formInspection [
	"WRITER.md §W10.4: the operations of a form drawn on a recorded page map to the form record's command records; formUsedTwice draws the form twice on its first page and once on its second, so each form command has its operations three times"
	<gtExample>
	| inspection formRecord formDrawings pageRecords |
	inspection := GtPdfwImageExamples new formUsedTwice inspection.
	self assert: inspection unmappedOperations isEmpty.
	formRecord := (inspection execution records first commandRecords at: 2)
				formRecord.
	formDrawings := 3.
	formRecord commandRecords do: 
			[:each |
			self assert: (inspection operationsOf: each) size
				equals: each operators size * formDrawings].
	pageRecords := inspection execution records
				flatCollect: [:each | each commandRecords].
	self assert: inspection commandRecords size
		equals: pageRecords size + formRecord commandRecords size.
	self assert: inspection commandRecords size equals: 11.
	^inspection
]

{ #category : 'support' }
GtPdfwPlayerExamples >> formOf: aPreviewElement [
	"Draw the element headless, as WRITER.md §W10.1 says"
	| canvas |
	aPreviewElement forceLayout.
	canvas := Bloc preferableSpartaCanvas
				extent: aPreviewElement extent ceiling.
	aPreviewElement fullDrawOnSpartaCanvas: canvas.
	^canvas asForm
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> geometryCheckOfASecondPageWithMutool [
	"WRITER.md §W14.2: the check compares the first recorded page with the same page of the file, here page 2 after an empty page; without mutool the check is not run"
	<gtExample>
	| size script execution check |
	size := GtPdfwPageSize width: 320 height: 320.
	script := GtPdfwScript
				commands: 
					{GtPdfwBeginPageCommand pageSize: size.
					GtPdfwEndPageCommand new}
							, self geometryScript commands.
	execution := (GtPdfwExecution
				inMemorySource: script commandSource
				mode: GtPdfwReadableMode new
				recording: (GtPdfwRecordPages pages: (2 to: 2)))
				run;
				yourself.
	GtPdfwOracle assertedCheckOf: execution.
	check := GtPdfwGeometryCheck execution: execution.
	self assert: check isSuccess description: [check cells printString].
	^check
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> geometryCheckWithMutool [
	"WRITER.md §W14.2: no cell of the preview differs from mutool's raster; without mutool the check is not run"
	<gtExample>
	| execution check |
	execution := self geometryScript execution.
	GtPdfwOracle assertedCheckOf: execution.
	check := GtPdfwGeometryCheck execution: execution.
	self assert: check isSuccess description: [check cells printString].
	check wasRun
		ifTrue: 
			[self assert: check previewForm extent equals: 320 @ 320.
			self assert: check rasterForm extent equals: 320 @ 320].
	^check
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> geometryScript [
	"WRITER.md §W14.2: a 320 x 320 page of fills whose edges lie on multiples of 16 points, and text smaller than one cell row"
	<gtExample>
	| script |
	script := GtPdfwScript new.
	script page: (GtPdfwPageSize width: 320 height: 320)
		do: 
			[:page |
			page
				fillColor: Color blue;
				fillRectangle: (16 @ 16 extent: 96 @ 64);
				fillColor: (Color green alpha: 0.5);
				fillRectangle: (64 @ 48 extent: 96 @ 64);
				transform: (GtPdfwMatrix translation: 160 @ 160)
					do: 
						[:group |
						group
							fillColor: Color red;
							fillRectangle: (32 @ 32 extent: 64 @ 64)];
				clip: (16 @ 160 extent: 64 @ 64)
					do: 
						[:group |
						group
							fillColor: Color black;
							fillRectangle: (0 @ 0 extent: 128 @ 208)];
				fillColor: Color black;
				font: GtPdfwFonts sansRegular size: 10;
				text: 'Geometry' at: 32 @ 288].
	^script
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> inspectionWithMutool [
	"WRITER.md §W10.4: the inspection with a mutool backend when it is available; every operation of the recorded page maps to a command"
	<gtExample>
	| inspection |
	inspection := GtPdfwInspection
				executionWithMutool: self shapesScript execution.
	self assert: inspection unmappedOperations isEmpty.
	self assert: inspection document pages size equals: 1.
	(GtPdfiMutoolBackend rasterScale: 1) isAvailable
		ifTrue: 
			[self assert: inspection document pages first raster form extent
				equals: 596 @ 842].
	^inspection
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> mutoolCheckOfSomePages [
	"WRITER.md §W14.2: check 5 alone, on the pages asked for; without mutool it is skipped and the result still succeeds"
	<gtExample>
	| result |
	result := GtPdfwOracle checkWithMutool: self shapesScript execution
				pages: (1 to: 1).
	self assert: result isSuccess description: [result mismatches printString].
	self assert: (result checks collect: [:each | each number]) asArray
		equals: #(5).
	^result
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> playerOnAPageSource [
	<gtExample>
	| player |
	player := GtPdfwPlayer on: (GtPdfwExamplesPageSource pages: 3).
	player runToEndOfPage.
	self assert: player execution currentCommand isEndPage.
	self assert: player execution pageCount equals: 1.
	player
		runToEndOfPage;
		step.
	self assert: player execution currentPageIndex equals: 3.
	player runTo: player commands size.
	self assert: player execution isFinished.
	self assert: player execution pageCount equals: 3.
	GtPdfwOracle assertedCheckOf: player execution.
	^player
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfACommandBeforeThePage [
	<gtExample>
	| script preview |
	script := GtPdfwScript new.
	script outline: 'Start' level: 1 destination: 'start'.
	script page: GtPdfwPageSize a4
		do: [:page | page destination: 'start' top: 800].
	preview := (GtPdfwScriptEntry script: script index: 1) preview.
	self assert: preview reason
		equals: 'This command comes before the first page.'.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfACommandBetweenPages [
	"WRITER.md §W13: a command after the end of a page and before the next page has no page to show"
	<gtExample>
	| script preview |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: [:page | page destination: 'start' top: 800].
	script outline: 'Start' level: 1 destination: 'start'.
	script page: GtPdfwPageSize letter do: [:page | ].
	preview := (GtPdfwScriptEntry script: script index: 4) preview.
	self assert: (script commands at: 4) class equals: GtPdfwOutlineCommand.
	self assert: preview reason equals: 'This command comes between pages.'.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfAForm [
	<gtExample>
	| form preview |
	form := GtPdfwImageExamples new shapesForm.
	preview := form preview.
	self assert: preview pageSize
		equals: (GtPdfwPageSize width: form bounds width height: form bounds height).
	self assert: preview commands size equals: form commands size + 1.
	self formOf: preview asElement.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfAFormWithoutWidth [
	"A form with a side of 0 (a line, an empty element) draws nothing visible, so its preview says so"
	<gtExample>
	| preview |
	preview := (GtPdfwForm bounds: (0 @ 0 corner: 0 @ 10) commands: #())
				preview.
	self assert: preview reason
		equals: 'A form without width or height draws nothing visible.'.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfAGlyphRun [
	<gtExample>
	| run preview form |
	run := GtPdfwFonts sansRegular glyphRunFor: 'Hello' size: 20.
	preview := run preview.
	self assert: preview pageSize width equals: run width + 20.
	self assert: preview commands size equals: 1.
	form := self formOf: preview asElement.
	self assert: form colorsUsed size > 2.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfALinkInAGroup [
	"WRITER.md §W5.6, §W10.1: a link and a destination are in page coordinates, so their highlight ignores the groups open around them"
	<gtExample>
	| script preview |
	script := GtPdfwScript new.
	script page: GtPdfwPageSize a4
		do: 
			[:page |
			page transform: (GtPdfwMatrix translation: 100 @ 100)
				do: 
					[:group |
					group
						link: (0 @ 0 extent: 10 @ 10) toUri: 'https://gtoolkit.com';
						destination: 'here' top: 50]].
	preview := (GtPdfwScriptEntry script: script index: 3) preview.
	self assert: preview highlight matrix isIdentity.
	self
		assert: (GtPdfwScriptEntry script: script index: 4) preview highlight
				matrix isIdentity.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfAPath [
	<gtExample>
	| path preview |
	path := GtPdfwPath build: 
					[:aPath |
					aPath
						moveTo: 10 @ 10;
						lineTo: 110 @ 10;
						curveTo: 110 @ 60
							via: 140 @ 10
							and: 140 @ 60;
						close].
	preview := path preview.
	self assert: preview pageSize
		equals: (GtPdfwPageSize width: 150 height: 70).
	self
		assert: (preview commands collect: [:each | each description]) asArray
		equals: #('group matrix 1 0 0 1 0 0' 'stroke path 4 segments rgb 0 0 0 width 1' 'end group').
	self formOf: preview asElement.
	self assert: (GtPdfwPath build: [:aPath | ]) preview reason
		equals: 'An empty path draws nothing.'.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewOfAScriptEntry [
	"WRITER.md §W13: the page up to and including the command, outlined under the transforms of the groups open at that point"
	<gtExample>
	| preview |
	preview := (GtPdfwScriptEntry script: self shapesScript index: 5) preview.
	self assert: preview commands size equals: 4.
	self assert: preview highlight command description
		equals: 'fill rect 0 0 50 50 rgb 1 0 0'.
	self assert: preview highlight matrix
		equals: (GtPdfwMatrix rotation: 30) * (GtPdfwMatrix translation: 300 @ 300).
	self formOf: preview asElement.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewTargetChecksPlacement [
	<gtExample>
	| target rejected |
	target := GtPdfwPreviewTarget page: GtPdfwPageSize a4.
	rejected := 
			[target run: {GtPdfwEndGroupCommand new}.
			false] on: GtPdfwCommandError
					do: [:anError | true].
	self assert: rejected.
	self assert: target preview commands isEmpty.
	^target
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> previewsOfTextImagesAndForms [
	"Text as glyph outlines, raster and JPEG images and forms draw headless without error"
	<gtExample>
	| executions previews |
	executions :=
			{GtPdfwTextExamples new helloWorldExecution.
			GtPdfwImageExamples new jpegPage.
			GtPdfwImageExamples new translucentRasterPage.
			GtPdfwImageExamples new formUsedTwice}.
	previews := executions
				flatCollect: [:each | each records collect: [:record | record preview]].
	self assert: previews size equals: 5.
	previews
		do: [:each | self assert: (self formOf: each asElement) colorsUsed size > 2].
	^previews
]

{ #category : 'support' }
GtPdfwPlayerExamples >> recordSummaryOf: anExecution [
	"Index, description, byte interval, operators and object numbers of every record (WRITER.md §W14.3, W5)"
	^((anExecution records flatCollect: [:each | each commandRecords])
		, anExecution documentRecords collect: 
				[:each |
				
				{each index.
				each command description.
				each interval.
				each operators asArray.
				(each objects collect: [:object | object number]) asArray}])
		asArray
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> renderedCurrentPageWithMutool [
	"WRITER.md §W10.3, Render with mutool: the current page's PDF rendered at scale 1; without mutool a sentence that says so"
	<gtExample>
	| player rendered |
	player := self shapesPlayer.
	player runTo: 5.
	rendered := GtPdfwInspection renderedCurrentPageOf: player execution.
	(GtPdfiMutoolBackend rasterScale: 1) isAvailable
		ifTrue: [self assert: rendered raster form extent equals: 596 @ 842]
		ifFalse: [self assert: (rendered includesSubstring: 'not available')].
	^rendered
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> shapesInspection [
	"WRITER.md §W14.3 (W5): the inspection maps every operation of the shapes page to its command"
	<gtExample>
	| execution inspection |
	execution := GtPdfwDrawingExamples new shapesExecution.
	inspection := execution inspection.
	self assert: inspection operations size equals: 37.
	self assert: inspection unmappedOperations isEmpty.
	self assertEveryOperationMapsToItsCommand: inspection.
	inspection operations do: 
			[:each |
			| record |
			record := inspection commandRecordOf: each
						ifNone: [nil error: 'not mapped'].
			self assert: (record interval includes: each range start + 1).
			self assert: (record interval includes: each range stop)].
	self
		assert: (inspection commandRecordOf: inspection operations first ifNone: [])
				command description
		equals: 'fill rect 72 700 100 50 rgb 0 0 1'.
	^inspection
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> shapesPagePreview [
	<gtExample>
	| preview |
	preview := GtPdfwDrawingExamples new shapesExecution records first preview.
	self assert: preview pageSize equals: GtPdfwPageSize a4.
	self assert: preview commands size equals: 14.
	self assert: (preview commands allSatisfy: [:each | each isContent]).
	self assert: preview commands first description
		equals: 'fill rect 72 700 100 50 rgb 0 0 1'.
	^preview
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> shapesPagePreviewElement [
	"WRITER.md §W14.3 (W5): the preview element of the shapes page draws headless without error and has the page's ratio"
	<gtExample>
	| element form colorAt |
	element := self shapesPagePreview asElement.
	element forceLayout.
	self assert: element pixelsPerPoint equals: 400 / GtPdfwPageSize a4 width.
	self assert: (element extent x - 400) abs < 0.001.
	self
		assert: (element extent y / element extent x
				- (GtPdfwPageSize a4 height / GtPdfwPageSize a4 width)) abs
				< 0.001.
	element
		pixelsPerPoint: 1;
		showsOverlay: false.
	form := self formOf: element.
	colorAt := [:aPoint | form colorAt: aPoint x @ (841 - aPoint y)].
	self assert: (colorAt value: 100 @ 725) equals: Color blue.
	self assert: (colorAt value: 309 @ 334) equals: Color red.
	self assert: (colorAt value: 100 @ 450) equals: Color blue.
	self assert: (colorAt value: 60 @ 385) equals: Color white.
	self assert: (colorAt value: 10 @ 10) equals: Color white.
	^element
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> shapesPlayer [
	<gtExample>
	| player |
	player := GtPdfwPlayer on: self shapesScript.
	self assert: player commands size equals: 16.
	self assert: player execution nextIndex equals: 1.
	self assert: player execution isFinished not.
	^player
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> shapesPlayerActions [
	"WRITER.md §W10.3: the player's actions step, run to the end of the page, step back and restart; the two others spawn the current page rendered with mutool (a sentence without mutool) and its inspection"
	<gtExample>
	| player actions button spawned |
	player := self shapesPlayer.
	actions := ((GtPhlowActionsCollector new)
				pragmaNames: #(#gtAction);
				fromObject: player;
				context: GtPhlowContext new;
				collect) select: [:each | each definingMethod methodClass == GtPdfwPlayer].
	self assert: (actions collect: [:each | each label asString]) asArray
		equals: #('Step' 'Back' 'End of page' 'Restart' 'Render with mutool' 'Inspect PDF').
	button := BlElement new.
	spawned := OrderedCollection new.
	button when: GtPhlowObjectToSpawn
		do: [:anEvent | spawned add: anEvent object].
	(actions at: 1) actionBlock cull: button.
	self assert: player execution nextIndex equals: 2.
	(actions at: 3) actionBlock cull: button.
	self assert: player execution nextIndex equals: player commands size + 1.
	(actions at: 2) actionBlock cull: button.
	self assert: player execution nextIndex equals: player commands size.
	(actions at: 5) actionBlock cull: button.
	(actions at: 6) actionBlock cull: button.
	self assert: spawned size equals: 2.
	self assert: spawned last class equals: GtPdfwInspection.
	(actions at: 4) actionBlock cull: button.
	self assert: player execution nextIndex equals: 1.
	^actions
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> shapesPlayerAnnouncesSteps [
	<gtExample>
	| player announcements |
	player := self shapesPlayer.
	announcements := OrderedCollection new.
	player announcer
		when: GtPdfwPlayerStepped
		do: [:each | announcements add: each player]
		for: self.
	player
		step;
		step;
		stepBack;
		runToEndOfPage;
		restart;
		runTo: 4.
	self assert: announcements size equals: 6.
	self assert: (announcements allSatisfy: [:each | each == player]).
	self assert: player execution nextIndex equals: 5.
	player announcer unsubscribe: self.
	^player
]

{ #category : 'support' }
GtPdfwPlayerExamples >> shapesScript [
	^GtPdfwDrawingExamples new shapesScript
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> stepBackAfterTheEnd [
	"WRITER.md §W10.3: after the end, Back goes to the last command"
	<gtExample>
	| player |
	player := self shapesPlayer.
	player runTo: 100.
	self assert: player execution isFinished.
	GtPdfwOracle assertedCheckOf: player execution.
	player stepBack.
	self assert: player execution isFinished not.
	self assert: player execution nextIndex equals: 16.
	self assert: player execution nextCommand isEndPage.
	player step.
	self assert: player execution isFinished.
	self assert: player execution bytes equals: self shapesScript pdfBytes.
	^player
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> stepBackAtTheStartDoesNothing [
	<gtExample>
	| player execution |
	player := self shapesPlayer.
	execution := player execution.
	player stepBack.
	self assert: player execution == execution.
	self assert: player execution nextIndex equals: 1.
	^player
]

{ #category : 'examples' }
GtPdfwPlayerExamples >> stepBackGivesTheEarlierState [
	"WRITER.md §W14.3 (W5): stepping the shapes page to k and back once gives the records of runTo: k - 1"
	<gtExample>
	| player |
	player := self shapesPlayer.
	1 to: player commands size
		do: 
			[:k |
			| expected |
			player
				restart;
				runTo: k;
				stepBack.
			expected := (GtPdfwPlayer on: self shapesScript)
						runTo: k - 1;
						execution.
			self assert: player execution nextIndex equals: k.
			self assert: (self recordSummaryOf: player execution)
				equals: (self recordSummaryOf: expected).
			self assert: player execution currentPageRecord content
				equals: expected currentPageRecord content].
	^player
]
