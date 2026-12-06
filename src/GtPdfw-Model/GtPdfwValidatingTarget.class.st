"
I check that commands are executed where they are valid (inside a page, groups balanced, deferred pages resumed after the end of the source) and keep what that needs: the page count and the current page and its size, the deferred page indexes and sizes, and whether the source has ended. The other targets refine me; I write nothing.
"
Class {
	#name : 'GtPdfwValidatingTarget',
	#superclass : 'GtPdfwTarget',
	#instVars : [
		'pageCount',
		'isInsidePage',
		'groupDepth',
		'currentPageIndex',
		'deferredPageIndexes',
		'currentPageSize',
		'deferredPageSizes',
		'hasSourceEnded'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'executing' }
GtPdfwValidatingTarget >> beginCommandIndex: anInteger [
	
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> bytes [
	^ByteArray new
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> commandBytes [
	^ByteArray new
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> commandFormRecord [
	^GtPdfwNoFormRecord new
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> commandOperators [
	^#()
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> contentSize [
	^0
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> currentPageIndex [
	^currentPageIndex
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> currentPageReference [
	^GtPdfwNull value
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> currentPageSize [
	^currentPageSize
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> deferredContext [
	"WRITER.md §W5.10: a validating target knows no destinations or labels"
	^GtPdfwNoDeferredContext new
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> endOfSource [
	isInsidePage
		ifTrue: 
			[self reject: GtPdfwNoCommand new
				because: 'the source ended while a page is open'].
	hasSourceEnded := true
]

{ #category : 'validating' }
GtPdfwValidatingTarget >> ensureInsidePage: aCommand [
	isInsidePage ifFalse: [self reject: aCommand because: 'outside a page']
]

{ #category : 'validating' }
GtPdfwValidatingTarget >> ensureOutsidePage: aCommand [
	isInsidePage ifTrue: [self reject: aCommand because: 'inside a page']
]

{ #category : 'private' }
GtPdfwValidatingTarget >> enterContentOfForm [
	isInsidePage := true.
	groupDepth := 0
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeBeginGroup: aCommand [
	self ensureInsidePage: aCommand.
	groupDepth := groupDepth + 1
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeBeginPage: aCommand [
	self ensureOutsidePage: aCommand.
	isInsidePage := true.
	pageCount := pageCount + 1.
	currentPageIndex := pageCount.
	currentPageSize := aCommand pageSize.
	groupDepth := 0
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeDeferredPages: aCommand [
	"WRITER.md §W5.10: the deferred pages take their places in the page order at the command"
	self ensureOutsidePage: aCommand.
	aCommand count timesRepeat: 
			[pageCount := pageCount + 1.
			deferredPageIndexes add: pageCount.
			deferredPageSizes add: aCommand pageSize]
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeDestination: aCommand [
	self ensureInsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeEndGroup: aCommand [
	self ensureInsidePage: aCommand.
	groupDepth = 0 ifTrue: [self reject: aCommand because: 'no group is open'].
	groupDepth := groupDepth - 1
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeEndPage: aCommand [
	self ensureInsidePage: aCommand.
	groupDepth > 0
		ifTrue: [self reject: aCommand because: 'groups still open'].
	isInsidePage := false
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeFill: aCommand [
	self ensureInsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeForm: aCommand [
	self ensureInsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeImage: aCommand [
	self ensureInsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeInformation: aCommand [
	
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeLink: aCommand [
	self ensureInsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeOutline: aCommand [
	
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executePageLabel: aCommand [
	self ensureOutsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeResumeDeferredPage: aCommand [
	"WRITER.md §W6.2: valid at finish, outside a page"
	hasSourceEnded
		ifFalse: 
			[self reject: aCommand because: 'deferred pages are resumed only at finish'].
	self ensureOutsidePage: aCommand.
	deferredPageIndexes isEmpty
		ifTrue: [self reject: aCommand because: 'no deferred page is waiting'].
	isInsidePage := true.
	groupDepth := 0.
	currentPageIndex := deferredPageIndexes removeFirst.
	currentPageSize := deferredPageSizes removeFirst
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeStroke: aCommand [
	self ensureInsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> executeText: aCommand [
	self ensureInsidePage: aCommand
]

{ #category : 'executing' }
GtPdfwValidatingTarget >> finish [
	
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> groupDepth [
	^groupDepth
]

{ #category : 'views' }
GtPdfwValidatingTarget >> gtGraphicsStateFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Graphics state';
		question: 'Which graphics state is in effect, as the writer tracks it?';
		priority: 30;
		text: 
				['A validating target checks where commands are placed and tracks no graphics state.'
					asRopedText]
]

{ #category : 'views' }
GtPdfwValidatingTarget >> gtObjectsWrittenFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Objects written';
		question: 'Which PDF objects have been written so far?';
		priority: 40;
		text: ['A validating target writes no PDF objects.' asRopedText]
]

{ #category : 'views' }
GtPdfwValidatingTarget >> gtProblemsFor: aView [
	<gtView>
	^(GtPdfwProblem
		listOf: [self problems]
		question: 'Which problems has checking the commands found, and where did they come from?'
		on: aView) priority: 10
]

{ #category : 'initialization' }
GtPdfwValidatingTarget >> initialize [
	super initialize.
	pageCount := 0.
	isInsidePage := false.
	groupDepth := 0.
	currentPageIndex := 0.
	currentPageSize := GtPdfwPageSize width: 0 height: 0.
	deferredPageIndexes := OrderedCollection new.
	deferredPageSizes := OrderedCollection new.
	hasSourceEnded := false
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> isInsidePage [
	^isInsidePage
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> pageCount [
	^pageCount
]

{ #category : 'printing' }
GtPdfwValidatingTarget >> printOn: aStream [
	aStream
		nextPutAll: 'validating target, ';
		print: pageCount;
		nextPutAll: ' pages'
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> problems [
	^#()
]

{ #category : 'validating' }
GtPdfwValidatingTarget >> reject: aCommand because: aString [
	GtPdfwCommandError signalFor: aCommand reason: aString
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> writtenObjectCount [
	^0
]

{ #category : 'accessing' }
GtPdfwValidatingTarget >> writtenObjectsAfter: anInteger [
	^#()
]
