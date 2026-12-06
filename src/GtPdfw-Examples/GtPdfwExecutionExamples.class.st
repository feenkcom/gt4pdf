"
I show executions: stepping, running to an index or to the end of a page, recording policies, page sources taken page by page, and the records with their provenance.
"
Class {
	#name : 'GtPdfwExecutionExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'examples' }
GtPdfwExecutionExamples >> currentPageBeforeTheFirstPage [
	"WRITER.md §W10.2: before the first page there is no PDF of the current page"
	<gtExample>
	| execution noPage |
	execution := self unstartedShapesExecution.
	noPage := execution currentPagePdfBytes.
	self
		assert: (noPage ifPageExecution: [:each | false] ifNone: [:each | true]).
	self assert: noPage bytes == noPage.
	self assert: noPage reason notEmpty.
	^noPage
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> currentPageClosesOpenGroups [
	"WRITER.md §W10.2: one end group per open group, then an end page; the running execution is not changed"
	<gtExample>
	| execution pageExecution contentBefore |
	execution := self unstartedShapesExecution.
	execution runTo: 5.
	contentBefore := execution currentPageRecord content.
	pageExecution := execution currentPageExecution.
	self
		assert: (pageExecution records first commandRecords
				collect: [:each | each command description]) asArray
		equals: #('begin page 595.2756 841.8898' 'fill rect 72 700 100 50 rgb 0 0 1' 'fill rect 200 700 100 50 rgb 0 0 1' 'group matrix 0.866 0.5 -0.5 0.866 300 300' 'fill rect 0 0 50 50 rgb 1 0 0' 'end group' 'end page').
	self assert: execution nextIndex equals: 6.
	self assert: execution currentPageRecord content equals: contentBefore.
	self assert: execution target groupDepth equals: 1.
	GtPdfwOracle assertedCheckOf: pageExecution.
	^pageExecution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> currentPageOfANotRecordedPage [
	"WRITER.md §W10.2: a page that is not recorded has no PDF of the current page"
	<gtExample>
	| execution |
	execution := GtPdfwExecution
				inMemorySource: self threePageScript commandSource
				mode: GtPdfwReadableMode new
				recording: (GtPdfwRecordPages pages: (2 to: 2)).
	execution runTo: 2.
	self
		assert: (execution currentPageExecution ifPageExecution: [:each | false]
				ifNone: [:each | true]).
	execution
		runToEndOfPage;
		step.
	self assert: (execution currentPageExecution
				ifPageExecution: [:each | each pageCount = 1]
				ifNone: [:each | false]).
	execution currentPageExecution
		ifPageExecution: [:each | GtPdfwOracle assertedCheckOf: each]
		ifNone: [:each | ].
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> currentPagePdfAfterEveryStep [
	"WRITER.md §W14.3 (W5): the PDF of the current page passes the oracle after every step from the first begin page on; at the end it is the shapes document itself"
	<gtExample>
	| execution sizes |
	execution := self unstartedShapesExecution.
	sizes := OrderedCollection new.
	[execution isFinished] whileFalse: 
			[| pageExecution |
			execution step.
			pageExecution := execution currentPageExecution.
			GtPdfwOracle assertedCheckOf: pageExecution.
			self assert: pageExecution pageCount equals: 1.
			sizes add: pageExecution bytes size].
	self assert: sizes first equals: 523.
	self assert: sizes asArray
		equals: #(523 590 650 746 804 804 861 955 1024 1024 1144 1332 1486 1676 1814 1814).
	self assert: execution currentPagePdfBytes equals: execution bytes.
	^execution
]

{ #category : 'debugger' }
GtPdfwExecutionExamples >> debuggerStopsOnACommandError [
	"WRITER.md §W10.5, §W12: Next command and End of page stop on an error the debugger captured, and never resume it. The session is dropped without terminating it, as in debuggerWithoutAWindow"
	<gtExample>
	| execution halt session |
	execution := GtPdfwExecution
				inMemorySource: (GtPdfwScript commands: 
							{GtPdfwBeginPageCommand pageSize: GtPdfwPageSize a4.
							GtPdfwEndGroupCommand new.
							GtPdfwEndPageCommand new})
						commandSource
				mode: GtPdfwReadableMode new
				recording: GtPdfwRecordAll new.
	[execution runHalting] on: GtPdfwCommandHalt
		do: 
			[:aHalt |
			halt := aHalt.
			session := GtDebugSession forExceptionFromExampleFor: aHalt].
	session interruptedContext push: nil.
	halt nextCommandIn: session.
	self assert: execution nextIndex equals: 2.
	halt nextCommandIn: session.
	self assert: session exception messageText
		equals: 'no group is open: end group'.
	self assert: execution nextIndex equals: 2.
	halt endOfPageIn: session.
	halt nextCommandIn: session.
	self assert: session exception messageText
		equals: 'no group is open: end group'.
	self assert: execution nextIndex equals: 2.
	self assert: execution isFinished not.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> debuggerWithoutAWindow [
	"WRITER.md §W10.5: the halt before the first command, its debug session, the execution's context views and the halt's stack actions, Next command and End of page; End of page sets the halt as the session's exception once, not once per command, so the session's exception history grows by an action, not by a page. The session is dropped without terminating it (its stack is a copy of this example's)"
	<gtExample>
	| execution halt session viewTitles actionLabels historySize |
	execution := self unstartedShapesExecution.
	[execution runHalting] on: GtPdfwCommandHalt
		do: 
			[:aHalt |
			halt := aHalt.
			session := GtDebugSession forExceptionFromExampleFor: aHalt].
	self assert: halt execution == execution.
	self assert: halt signalerContext receiver == execution.
	self assert: execution nextIndex equals: 1.
	viewTitles := ((GtPhlowViewsCollector new)
				pragmaName: #gtContextView;
				fromObject: execution;
				collect) collect: [:each | each title asString].
	self assert: viewTitles asArray
		equals: #('Page preview' 'Content bytes' 'Next command' 'Graphics state').
	actionLabels := ((GtPhlowActionsCollector new)
				pragmaNames: #(#gtStackAction);
				fromObject: halt;
				context: GtPhlowContext new;
				collect) collect: [:each | each label asString].
	self assert: actionLabels asArray equals: #('Next command' 'End of page').
	"The frozen signaler context waits for the value of its signal: a resumed halt answers nil (DECISIONS W-041)"
	session interruptedContext push: nil.
	halt nextCommandIn: session.
	self assert: execution nextIndex equals: 2.
	self assert: execution currentCommand isBeginPage.
	self assert: session exception == halt.
	halt nextCommandIn: session.
	self assert: execution nextIndex equals: 3.
	historySize := session exceptionsHistory size.
	halt endOfPageIn: session.
	self assert: execution currentCommand isEndPage.
	self assert: execution nextIndex equals: 17.
	self assert: execution isFinished.
	self assert: session exceptionsHistory size - historySize <= 2.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> emptyScriptHasNoPages [
	<gtExample>
	| error |
	error := 
			[GtPdfwScript new execution.
			nil] on: GtPdfwWriterError
					do: [:anError | anError messageText].
	self assert: error equals: 'A document needs at least one page'.
	^error
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> executionAfterOneStep [
	<gtExample>
	| execution |
	execution := self executionBeforeTheFirstStep.
	execution step.
	self assert: execution nextIndex equals: 2.
	self assert: execution currentCommand description
		equals: 'begin page 595.2756 841.8898'.
	self assert: execution nextCommand description
		equals: 'fill rect 72 700 100 50 rgb 0 0 1'.
	self assert: execution currentPageIndex equals: 1.
	self assert: execution records size equals: 1.
	self assert: execution currentPageRecord commandRecords size equals: 1.
	self assert: execution currentPageRecord pageReference number equals: 3.
	self assert: execution currentPageRecord content isEmpty.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> executionBeforeTheFirstStep [
	<gtExample>
	| execution |
	execution := self unstartedShapesExecution.
	self assert: execution nextIndex equals: 1.
	self assert: execution nextCommand description
		equals: 'begin page 595.2756 841.8898'.
	self assert: execution currentCommand class equals: GtPdfwNoCommand.
	self assert: execution isFinished not.
	self assert: execution records isEmpty.
	self assert: execution source pendingCommands size equals: 15.
	self assert: execution currentPageRecord commandRecords isEmpty.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> executionRunToEndOfPage [
	<gtExample>
	| execution |
	execution := self executionRunToFive.
	execution runToEndOfPage.
	self assert: execution currentCommand isEndPage.
	self assert: execution nextIndex equals: 17.
	self assert: execution isFinished.
	self assert: execution nextCommand class equals: GtPdfwNoCommand.
	self assert: (MD5 hashMessage: execution bytes) hex asUppercase
		equals: '645B9CF5713C1BE3AFACF2F598E31E14'.
	execution step.
	self assert: execution nextIndex equals: 17.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> executionRunToFive [
	<gtExample>
	| execution |
	execution := self executionAfterOneStep.
	execution runTo: 5.
	self assert: execution nextIndex equals: 6.
	self assert: execution currentCommand description
		equals: 'fill rect 0 0 50 50 rgb 1 0 0'.
	self assert: execution currentPageRecord content size equals: 263.
	self assert: execution currentPageRecord lastCommandRecord interval
		equals: (206 to: 263).
	self assert: execution target tracker depth equals: 1.
	self assert: execution target tracker state fillColor equals: #(1 0 0).
	self assert: execution source pendingCommands size equals: 10.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> noRecording [
	<gtExample>
	| execution |
	execution := GtPdfwExecution
				unrecordedRunOf: self shapesScript commandSource
				mode: GtPdfwReadableMode new.
	self assert: execution records isEmpty.
	self assert: execution currentPageRecord commandRecords isEmpty.
	self assert: (MD5 hashMessage: execution bytes) hex asUppercase
		equals: '645B9CF5713C1BE3AFACF2F598E31E14'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> oracleRejectsOperatorsOfAnotherPage [
	<gtExample>
	| result |
	result := GtPdfwOracleResult
				checks: (GtPdfwOracle new
						setBytes: GtPdfwDrawingExamples new fillAlone bytes
						pageCount: 1
						records: GtPdfwDrawingExamples new shapesExecution records) executionChecks.
	self assert: result isSuccess not.
	self assert: (result checkNumbered: 1) isSuccess.
	self assert: (result checkNumbered: 2) isSuccess.
	self assert: (result checkNumbered: 3) isSuccess not.
	self assert: (result checkNumbered: 3) mismatches first actual
		equals: 'rg re f'.
	^result
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> pageSourceAsksForPagesOneAtATime [
	<gtExample>
	| source execution |
	source := GtPdfwExamplesPageSource pages: 3.
	execution := GtPdfwExecution
				inMemorySource: source
				mode: GtPdfwReadableMode new
				recording: GtPdfwRecordAll new.
	self assert: source askedPages equals: #(1).
	execution runTo: 3.
	self assert: source askedPages equals: #(1).
	execution step.
	self assert: execution currentCommand isEndPage.
	self assert: source askedPages equals: #(1 2).
	execution run.
	self assert: source askedPages equals: #(1 2 3).
	self assert: execution pageCount equals: 3.
	self assert: execution source pendingCommands isEmpty.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> provenanceOfShapesBytes [
	<gtExample>
	| pageRecord |
	pageRecord := GtPdfwDrawingExamples new shapesExecution records first.
	self assert: (pageRecord recordAt: 1) index equals: 2.
	self assert: (pageRecord recordAt: 100) index equals: 3.
	self assert: (pageRecord recordAt: 205) index equals: 4.
	self assert: (pageRecord recordAt: 869) index equals: 15.
	self assert: (pageRecord commandRecords at: 2) bytes asString
		equals: (String lf
				join: #('% 2 fill rect 72 700 100 50 rgb 0 0 1' '0 0 1 rg' '72 700 100 50 re' 'f' '')).
	self assert: (pageRecord commandRecords at: 16) bytes isEmpty.
	self assert: (pageRecord commandRecords
				allSatisfy: [:each | each pageRecord == pageRecord]).
	^pageRecord
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> recordingOnePageOfThree [
	<gtExample>
	| execution |
	execution := (GtPdfwExecution
				inMemorySource: self threePageScript commandSource
				mode: GtPdfwReadableMode new
				recording: (GtPdfwRecordPages pages: (2 to: 2)))
				run;
				yourself.
	self assert: execution pageCount equals: 3.
	self assert: execution records size equals: 1.
	self assert: execution records first pageIndex equals: 2.
	self assert: execution records first pageReference number equals: 6.
	self
		assert: (execution records first commandRecords
				collect: [:each | each index]) asArray
		equals: (6 to: 10) asArray.
	self
		assert: execution records first commandRecords last objectNumbersAndKinds
		equals: #(#(7 'Content') #(8 'Annotation') #(6 'Page')).
	self assert: execution documentRecords isEmpty.
	self assert: execution problems isEmpty.
	self assert: execution bytes equals: self threePageScript pdfBytes.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> retainedStateWhileWriting [
	<gtExample>
	| execution state |
	execution := self unstartedShapesExecution.
	execution runTo: 15.
	state := execution target documentWriter retainedState.
	self assert: (state countOf: 'page references') equals: 1.
	self assert: (state countOf: 'graphics-state references') equals: 2.
	self assert: (state countOf: 'destinations') equals: 1.
	self assert: (state countOf: 'destination names linked') equals: 1.
	self assert: (state countOf: 'open page: content bytes') equals: 869.
	self assert: (state countOf: 'open page: resource names') equals: 2.
	self assert: (state countOf: 'open page: link annotations') equals: 1.
	execution run.
	GtPdfwOracle assertedCheckOf: execution.
	state := execution target documentWriter retainedState.
	self assert: (state countOf: 'open page: content bytes') equals: 0.
	self assert: (state countOf: 'objects (offset, MD5, kind)') equals: 8.
	^state
]

{ #category : 'support' }
GtPdfwExecutionExamples >> shapesScript [
	^GtPdfwDrawingExamples new shapesScript
]

{ #category : 'support' }
GtPdfwExecutionExamples >> threePageScript [
	| script |
	script := GtPdfwScript new.
	1 to: 3
		do: 
			[:index |
			script page: GtPdfwPageSize a4
				do: 
					[:page |
					page
						fillColor: (Color gray: index / 10);
						fillRectangle: (72 @ 700 extent: 100 @ 50);
						link: (72 @ 700 extent: 100 @ 50)
							toDestination: 'page-' , (index \\ 3 + 1) printString;
						destination: 'page-' , index printString top: 800]].
	^script
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> threePagesWithLinksBetweenThem [
	<gtExample>
	| execution |
	execution := self threePageScript execution.
	self assert: execution records size equals: 3.
	self assert: execution problems isEmpty.
	self
		assert: (execution target documentWriter destinationPageIndexOf: 'page-3')
		equals: 3.
	self
		assert: (execution target documentWriter destinationPageIndexOf: 'nowhere')
		equals: 0.
	self assert: (execution bytes asString lines
				includes: '<< /Names [(page-1) [3 0 R /XYZ 0 800 0] (page-2) [6 0 R /XYZ 0 800 0] (page-3) [9 0 R /XYZ 0 800 0]] >>').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'support' }
GtPdfwExecutionExamples >> unstartedShapesExecution [
	^GtPdfwExecution
		inMemorySource: self shapesScript commandSource
		mode: GtPdfwReadableMode new
		recording: GtPdfwRecordAll new
]

{ #category : 'examples' }
GtPdfwExecutionExamples >> validatingTargetWritesNothing [
	<gtExample>
	| execution |
	execution := (GtPdfwExecution
				source: self shapesScript commandSource
				target: GtPdfwValidatingTarget new
				recording: GtPdfwRecordAll new)
				run;
				yourself.
	self assert: execution isFinished.
	self assert: execution pageCount equals: 1.
	self assert: execution bytes isEmpty.
	self assert: execution records first commandRecords size equals: 16.
	self assert: (execution records first commandRecords
				allSatisfy: [:each | each operators isEmpty]).
	^execution
]
