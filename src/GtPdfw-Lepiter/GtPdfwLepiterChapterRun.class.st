"
One build of the chapters of a GtPdfwLepiterChapterSource: the chapters it builds add to its own problems, statistics, code appendix and memory measurement. Each export, and each chapter built alone for a view or a player, uses a new run, so building never changes the source.
"
Class {
	#name : 'GtPdfwLepiterChapterRun',
	#superclass : 'GtPdfwChapterSource',
	#instVars : [
		'source',
		'appendix',
		'problems',
		'statistics',
		'memory'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterChapterRun class >> source: aLepiterChapterSource [
	^self new setSource: aLepiterChapterSource
]

{ #category : 'building' }
GtPdfwLepiterChapterRun >> addProblem: aProblem [
	problems add: aProblem
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> appendix [
	^appendix
]

{ #category : 'building' }
GtPdfwLepiterChapterRun >> appendixChapter [
	^appendix chapterWith: (GtPdfwLepiterHighlighter style: self export style)
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> chapterAt: anIndex [
	"WRITER.md §W8.6, §W15.9: a newly built chapter; memory is measured when the chapters before it are done"
	memory sample: 'before chapter ' , anIndex printString.
	^(source entries at: anIndex) chapterIn: self
]

{ #category : 'building' }
GtPdfwLepiterChapterRun >> chapterOfPage: aLePage level: anInteger [
	| build |
	build := GtPdfwLepiterBuild chapterSource: self page: aLePage.
	^GtPdfwChapter
		title: aLePage title
		level: anInteger
		destinationName: (self linkResolver destinationOfPage: aLePage)
		blocks: (build blocksOfSnippets: aLePage children depth: 0)
		origin: (GtPdfwLepiterPageOrigin page: aLePage)
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> destinationNameAt: anIndex [
	^source destinationNameAt: anIndex
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> export [
	^source export
]

{ #category : 'views' }
GtPdfwLepiterChapterRun >> gtChaptersFor: aView [
	"A chapter opened from here is built in a run of its own, so that viewing changes nothing in this run"
	<gtView>
	^(aView forward)
		title: 'Chapters';
		question: 'Which chapters, at which levels, with which destinations, does this run build?';
		priority: 10;
		object: [source];
		view: #gtChaptersFor:
]

{ #category : 'views' }
GtPdfwLepiterChapterRun >> gtProblemsFor: aView [
	<gtView>
	^GtPdfwProblem
		listOf: [self problems]
		question: 'What could the chapters built so far in this run not do exactly as asked, and from which snippet did it come?'
		on: aView
]

{ #category : 'views' }
GtPdfwLepiterChapterRun >> gtStyleFor: aView [
	<gtView>
	^(aView forward)
		title: 'Style';
		question: 'With which style are the chapters of this run built and laid out?';
		priority: 20;
		object: [source];
		view: #gtStyleFor:
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> levelAt: anIndex [
	^source levelAt: anIndex
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> linkResolver [
	^source linkResolver
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> memory [
	^memory
]

{ #category : 'initialization' }
GtPdfwLepiterChapterRun >> memory: aMemoryPolicy [
	memory := aMemoryPolicy
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> problems [
	^problems asArray
]

{ #category : 'initialization' }
GtPdfwLepiterChapterRun >> setSource: aLepiterChapterSource [
	source := aLepiterChapterSource.
	appendix := aLepiterChapterSource export newAppendix.
	problems := GtPdfwProblemList new.
	statistics := GtPdfwLepiterStatistics new.
	memory := GtPdfwNoMemoryMeasurement new
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> size [
	^source size
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> source [
	^source
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> statistics [
	^statistics
]

{ #category : 'accessing' }
GtPdfwLepiterChapterRun >> titleAt: anIndex [
	^source titleAt: anIndex
]
