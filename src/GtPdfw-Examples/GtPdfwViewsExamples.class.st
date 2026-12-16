"
I exercise the views of the GtPdfw classes on a few representative objects and check that every class with views has a representative.
"
Class {
	#name : 'GtPdfwViewsExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'support' }
GtPdfwViewsExamples >> assertViewsOf: aCollection [
	aCollection do: [:each | self assertObjectPhlowViewsFor: each].
	^aCollection
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> blocRepresentatives [
	"A vector figure, whose Picture view forwards to a form, a recording canvas with a fallback feature, and the problem of a raster fallback"
	| figures |
	figures := GtPdfwFigureExamples new.
	^
	{figures vectorFigureOfNestedElement.
	figures recordingOfShadowElement.
	figures rasterFallbackOfShadow problems first}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> drawingRepresentatives [
	| drawing script |
	drawing := GtPdfwDrawingExamples new.
	script := drawing shapesScript.
	^
	{drawing pathWithCurve.
	script commands second.
	GtPdfwNoOrigin new.
	GtPdfwNoOrigin new summary.
	script.
	GtPdfwScriptEntry script: script index: 12.
	GtPdfwExamplesPageSource pages: 2.
	drawing linkToUndefinedDestinationAlone problems first.
	drawing shapesExecution target tracker}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> executionNullObjectRepresentatives [
	| validating |
	validating := GtPdfwExecutionExamples new validatingTargetWritesNothing.
	^
	{GtPdfwExecutionExamples new executionBeforeTheFirstStep.
	validating.
	validating target}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> executionRepresentatives [
	| execution |
	execution := GtPdfwDrawingExamples new shapesExecution.
	^
	{execution.
	execution target}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> flowNullObjectRepresentatives [
	"A flow document and a chapter source without chapters, a chapter without blocks"
	^
	{GtPdfwFlowDocument new.
	GtPdfwListChapterSource new.
	GtPdfwChapter
		title: 'Empty'
		level: 1
		destinationName: 'chapter-1'
		blocks: #()}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> flowRepresentatives [
	"One object per W6 class with views; blocks twice, a leaf and a container, because their trees differ"
	| flows layouts document chapter pages |
	flows := GtPdfwFlowExamples new.
	layouts := GtPdfwLayoutExamples new.
	document := flows smallBook.
	chapter := document chapterSource chapterAt: 1.
	pages := layouts tableSplitsWithHeaderRepeated.
	^
	{document.
	document chapterSource.
	chapter.
	chapter blocks first.
	chapter blocks at: 5.
	pages second.
	pages second boxes first.
	pages second boxes first commands first origin.
	GtPdfwStyle default.
	GtPdfwPageTemplate a4.
	flows tableOfContentsPageCounts}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> fontNullObjectRepresentatives [
	^
	{GtPdfwFontExamples new helloWorldCodes.
	GtPdfwNoFontSubset new.
	GtPdfwFontExamples new emptyGlyphOutline.
	GtPdfwFonts sansRegular glyphRunFor: '' size: 12}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> fontRepresentatives [
	| execution writer |
	execution := GtPdfwTextExamples new missingGlyphs.
	writer := execution target documentWriter.
	^
	{GtPdfwFonts sansRegular file.
	GtPdfwFonts sansRegular.
	GtPdfwFontExamples new helloWorldGlyphRun.
	writer fontResources first.
	writer fontResources first subset.
	GtPdfwFontExamples new outlineOfAdieresis.
	GtPdfwTextExamples new helloWorldScript commands second.
	execution problems first.
	writer}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> imageRepresentatives [
	| images execution |
	images := GtPdfwImageExamples new.
	execution := images formUsedTwice.
	^
	{images translucentRasterImage.
	images tinyJpeg.
	images shapesForm.
	(execution records first commandRecords at: 2) formRecord.
	execution target documentWriter.
	GtPdfwGraphicsStateTracker unknown}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> lepiterNullObjectRepresentatives [
	"The W7 objects without content: a figure cache without a directory and no memory measurement; with them a snippet origin, which lepiterRepresentatives, already close to the time limit, does not hold"
	| fixtures page |
	fixtures := GtPdfwLepiterFixtures new.
	page := fixtures pageTitled: 'Tables'.
	^
	{GtPdfwLepiterSnippetOrigin snippet: page children first page: page.
	GtPdfwFigureCache
		directory: FileLocator temp / 'gtpdfw' / 'no-such-figure-cache'.
	GtPdfwNoMemoryMeasurement new}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> lepiterRepresentatives [
	"One object per W7 class with views, with real content; a second origin summary whose snippet is in a registered database"
	| lepiter figures result origin |
	lepiter := GtPdfwLepiterExamples new.
	figures := GtPdfwFigureExamples new.
	result := lepiter fixtureExportWithoutFigures.
	origin := lepiter originChain.
	^
	{lepiter fixtureExport.
	lepiter fixtureExport chapterSource.
	lepiter chapterRunAfterOneChapter.
	result.
	origin.
	origin summary.
	lepiter originSummaryOfABookSnippet.
	(lepiter fixtureChapterSource chapterAt: 3) origin.
	lepiter secondExportReadsTheFigureCache.
	figures rasterFigureOfRedElement.
	figures failedFigure.
	result problems first.
	(GtPdfwProblemList new)
		add: result problems first;
		yourself}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> navigationRepresentatives [
	| navigation writer |
	navigation := GtPdfwNavigationExamples new.
	writer := navigation threeLevelOutline target documentWriter.
	^
	{writer.
	writer outline.
	writer outline roots first.
	navigation everyEntryInformation.
	navigation deferredPagesScript commands second}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> nullObjectRepresentatives [
	| writer fileWriter |
	writer := GtPdfwDocumentWriter
				on: (GtPdfwFileWriter on: (GtPdfwMemorySink mode: GtPdfwReadableMode new)).
	fileWriter := GtPdfwFileWriter
				on: (GtPdfwMemorySink mode: GtPdfwCompactMode new).
	fileWriter reserve.
	^
	{writer.
	fileWriter.
	GtPdfwDictionary new.
	GtPdfwSkippedCheck
		number: 5
		title: 'mutool reads the file'
		reason: 'not run: mutool is not available'.
	GtPdfwOracleResult checks: #()}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> objectRepresentatives [
	^
	{GtPdfwValueExamples new fontFileStream.
	GtPdfwValueExamples new contentStreams.
	GtPdfwValueExamples new indirectObjectAndStream}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> playerNullObjectRepresentatives [
	"The objects that stand for a missing page preview, page PDF or geometry check"
	^
	{GtPdfwPlayerExamples new previewOfACommandBeforeThePage.
	GtPdfwExecutionExamples new currentPageBeforeTheFirstPage.
	GtPdfwSkippedGeometryCheck reason: 'not run: mutool is not available'.
	GtPdfwPlayer on: GtPdfwScript new}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> playerRepresentatives [
	| players form |
	players := GtPdfwPlayerExamples new.
	form := GtPdfwGeometryCheck
				previewFormOf: players geometryScript execution records first preview.
	^
	{players shapesPagePreview.
	players shapesPlayerAnnouncesSteps.
	players shapesInspection.
	GtPdfwGeometryCheck previewForm: form rasterForm: form cells: #()}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> recordRepresentatives [
	| execution |
	execution := GtPdfwDrawingExamples new shapesExecution.
	^
	{execution records first.
	execution records first commandRecords at: 12.
	GtPdfwDrawingExamples new duplicateDestinations target documentWriter}
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> representatives [
	^self valueRepresentatives , self objectRepresentatives
		, self writerRepresentatives , self drawingRepresentatives
		, self executionRepresentatives , self recordRepresentatives
		, self nullObjectRepresentatives , self executionNullObjectRepresentatives
		, self fontRepresentatives , self fontNullObjectRepresentatives
		, self imageRepresentatives , self navigationRepresentatives
		, self playerRepresentatives , self playerNullObjectRepresentatives
		, self flowRepresentatives , self flowNullObjectRepresentatives
		, self lepiterRepresentatives , self lepiterNullObjectRepresentatives
		, self blocRepresentatives
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> valueRepresentatives [
	^
	{GtPdfwInteger value: 42.
	GtPdfwReal value: 1 / 3.
	GtPdfwName named: 'A B'.
	GtPdfwLiteralString textString: 'Grüße'.
	GtPdfwHexString bytes: #[0 1 254 255].
	GtPdfwReference number: 12.
	GtPdfwNull value.
	GtPdfwBoolean true.
	GtPdfwValueExamples new arrays second.
	GtPdfwValueExamples new readableDictionary}
]

{ #category : 'support' }
GtPdfwViewsExamples >> viewClasses [
	^((#('GtPdfw-Model' 'GtPdfw-Bloc' 'GtPdfw-Lepiter' 'GtPdfw-Tools' 'GtPdfw-Examples')
		flatCollect: [:each | each asPackage definedClasses])
			select: [:each | each methods anySatisfy: [:method | method hasPragmaNamed: #gtView]])
			asSortedCollection: [:a :b | a name <= b name]
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewClassesCovered [
	<gtExample>
	| representatives |
	representatives := self representatives.
	^self viewClasses asArray collect: 
			[:class |
			self assert: (representatives
						anySatisfy: [:each | each class includesBehavior: class])
				description: [class name , ' has no representative'].
			class
				-> (representatives detect: [:each | each class includesBehavior: class])]
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsBlocRepresentatives [
	<gtExample>
	^self assertViewsOf: self blocRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsDrawingRepresentatives [
	<gtExample>
	^self assertViewsOf: self drawingRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsExecutionNullObjects [
	<gtExample>
	^self assertViewsOf: self executionNullObjectRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsExecutionRepresentatives [
	<gtExample>
	^self assertViewsOf: self executionRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsFlowNullObjects [
	<gtExample>
	^self assertViewsOf: self flowNullObjectRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsFlowRepresentatives [
	<gtExample>
	^self assertViewsOf: self flowRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsFontNullObjects [
	<gtExample>
	^self assertViewsOf: self fontNullObjectRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsFontRepresentatives [
	<gtExample>
	^self assertViewsOf: self fontRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsImageRepresentatives [
	<gtExample>
	^self assertViewsOf: self imageRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsLepiterNullObjects [
	<gtExample>
	^self assertViewsOf: self lepiterNullObjectRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsLepiterRepresentatives [
	<gtExample>
	^self assertViewsOf: self lepiterRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsMemoryMeasurement [
	"A memory measurement with samples; the coverage guard uses the null measurement, because each sample costs a full garbage collection"
	<gtExample>
	^self assertViewsOf: {GtPdfwLepiterExamples new memoryMeasured}
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsNavigationRepresentatives [
	<gtExample>
	^self assertViewsOf: self navigationRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsNullObjects [
	<gtExample>
	^self assertViewsOf: self nullObjectRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsObjectRepresentatives [
	<gtExample>
	^self assertViewsOf: self objectRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsPlayerNullObjects [
	<gtExample>
	^self assertViewsOf: self playerNullObjectRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsPlayerRepresentatives [
	<gtExample>
	^self assertViewsOf: self playerRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsRecordRepresentatives [
	<gtExample>
	^self assertViewsOf: self recordRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsValueRepresentatives [
	<gtExample>
	^self assertViewsOf: self valueRepresentatives
]

{ #category : 'examples' }
GtPdfwViewsExamples >> viewsWriterRepresentatives [
	<gtExample>
	^self assertViewsOf: self writerRepresentatives
]

{ #category : 'representatives' }
GtPdfwViewsExamples >> writerRepresentatives [
	| writer result |
	writer := GtPdfwFileWriterExamples new twoEmptyPages.
	result := GtPdfwFileWriterExamples new emptyPageWithMutool.
	^
	{writer.
	writer fileWriter.
	writer retainedState.
	result.
	result checks first.
	GtPdfwFileWriterExamples new oracleRejectsWrongPageCount.
	GtPdfwFileWriterExamples new writeModeOptionsAnswerNewModes.
	GtPdfwConformanceExamples new srgbProfile}
]
