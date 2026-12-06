"
I am what a Lepiter export answers: the bytes or the file, the execution, the chapters' pages, figure and link statistics, problems, time and memory.
"
Class {
	#name : 'GtPdfwLepiterExportResult',
	#superclass : 'Object',
	#instVars : [
		'output',
		'execution',
		'chapters',
		'statistics',
		'problems',
		'totalTime',
		'retainedState',
		'memory'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterExportResult class >> chaptersOf: aChapterSource in: aFinishedExecution [
	"WRITER.md §W11.9: a chapter runs from the page of its destination to the page before the next chapter's"
	| writer firsts |
	writer := aFinishedExecution target documentWriter.
	firsts := (1 to: aChapterSource size) collect: 
					[:each |
					writer destinationPageIndexOf: (aChapterSource destinationNameAt: each)].
	^aChapterSource export entries withIndexCollect: 
			[:each :index |
			GtPdfwLepiterChapterPages
				page: each page
				title: each title
				level: each level
				firstPage: (firsts at: index)
				lastPage: (index < firsts size
						ifTrue: [(firsts at: index + 1) - 1]
						ifFalse: [aFinishedExecution pageCount])]
]

{ #category : 'instance creation' }
GtPdfwLepiterExportResult class >> output: aLepiterOutput execution: aFinishedExecution chapterSource: aChapterSource totalTime: aDuration memory: aMemoryPolicy [
	^self new
		setOutput: aLepiterOutput
		execution: aFinishedExecution
		chapters: (self chaptersOf: aChapterSource in: aFinishedExecution)
		statistics: aChapterSource statistics
		totalTime: aDuration
		memory: aMemoryPolicy
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> bytes [
	^output bytes
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> chapters [
	^chapters
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> execution [
	^execution
]

{ #category : 'views' }
GtPdfwLepiterExportResult >> gtChaptersFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Chapters';
		question: 'Which PDF pages does each Lepiter page fill, and at which level?';
		priority: 20;
		items: [chapters];
		column: 'Page' text: [:each | each title];
		column: 'Level'
			text: [:each | each level]
			width: 50;
		column: 'First'
			text: [:each | each firstPage]
			width: 50;
		column: 'Last'
			text: [:each | each lastPage]
			width: 50;
		send: [:each | each page]
]

{ #category : 'views' }
GtPdfwLepiterExportResult >> gtFiguresFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Figures';
		question: 'How many figures of each kind were drawn, failed, skipped or taken from the cache, and how long did they take?';
		priority: 30;
		items: [statistics figureCounts];
		column: 'Kind' text: [:each | each kind];
		column: 'Count'
			text: [:each | each count]
			width: 50;
		column: 'Raster'
			text: [:each | each raster]
			width: 50;
		column: 'Vector'
			text: [:each | each vector]
			width: 50;
		column: 'Failed'
			text: [:each | each failed]
			width: 50;
		column: 'Skipped'
			text: [:each | each skipped]
			width: 60;
		column: 'Cached'
			text: [:each | each cached]
			width: 60;
		column: 'Time (ms)'
			text: [:each | each milliseconds]
			width: 70
]

{ #category : 'views' }
GtPdfwLepiterExportResult >> gtLinksFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Links';
		question: 'How many page links became internal, public or appendix links, and how many could not be followed?';
		priority: 40;
		items: [statistics linkCounts];
		column: 'Links' text: [:each | each key];
		column: 'Count' text: [:each | each value]
]

{ #category : 'views' }
GtPdfwLepiterExportResult >> gtProblemsFor: aView [
	<gtView>
	^(GtPdfwProblem
		listOf: [problems]
		question: 'What could the export not do exactly as asked, and from which snippet did it come?'
		on: aView) priority: 50
]

{ #category : 'views' }
GtPdfwLepiterExportResult >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		question: 'What was written, how large is it, how long did it take, and what stays in memory?';
		priority: 10;
		items: 
				[
				{'Output' -> output.
				'PDF pages' -> self pageCount.
				'Chapters' -> chapters size.
				'Figures' -> statistics figureCount.
				'Figure time (ms)' -> statistics figureMilliseconds.
				'Problems' -> problems size.
				'Total time' -> totalTime.
				'Retained state' -> retainedState.
				'Memory' -> memory.
				'Execution' -> execution}];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value gtDisplayString];
		send: [:each | each value]
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> memory [
	^memory
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> output [
	^output
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> pageCount [
	^execution pageCount
]

{ #category : 'printing' }
GtPdfwLepiterExportResult >> printOn: aStream [
	aStream
		nextPutAll: 'Lepiter export of ';
		print: chapters size;
		nextPutAll: ' pages: ';
		print: self pageCount;
		nextPutAll: ' PDF pages, ';
		print: problems size;
		nextPutAll: ' problems'
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> problems [
	^problems
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> records [
	^execution records
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> retainedState [
	^retainedState
]

{ #category : 'initialization' }
GtPdfwLepiterExportResult >> setOutput: aLepiterOutput execution: aFinishedExecution chapters: anArray statistics: aStatistics totalTime: aDuration memory: aMemoryPolicy [
	output := aLepiterOutput.
	execution := aFinishedExecution.
	chapters := anArray.
	statistics := aStatistics.
	problems := aFinishedExecution problems.
	totalTime := aDuration.
	retainedState := aFinishedExecution target documentWriter retainedState.
	memory := aMemoryPolicy
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> size [
	^output size
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> statistics [
	^statistics
]

{ #category : 'accessing' }
GtPdfwLepiterExportResult >> totalTime [
	^totalTime
]
