"
I am the diff of two documents, A and B. I hold the object diff made with my noise rules, by default GtPdfiNoiseRule defaultRules, and one page diff per page number: a GtPdfiPageDiff where both documents have the page and a GtPdfiMissingPageDiff where only one has it.
"
Class {
	#name : 'GtPdfiDocumentDiff',
	#superclass : 'Object',
	#instVars : [
		'documentA',
		'documentB',
		'noiseRules',
		'objectDiff',
		'pageDiffs'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDocumentDiff class >> from: aDocument to: anotherDocument [
	^self
		from: aDocument
		to: anotherDocument
		noiseRules: GtPdfiNoiseRule defaultRules
]

{ #category : 'instance creation' }
GtPdfiDocumentDiff class >> from: aDocument to: anotherDocument noiseRules: aCollection [
	^self new setFrom: aDocument to: anotherDocument noiseRules: aCollection
]

{ #category : 'accessing' }
GtPdfiDocumentDiff >> documentA [
	^documentA
]

{ #category : 'accessing' }
GtPdfiDocumentDiff >> documentB [
	^documentB
]

{ #category : 'views' }
GtPdfiDocumentDiff >> gtMemoryFor: aView [
	<gtView>
	^(aView forward)
		title: 'Memory';
		question: 'How much memory do this diff and its two documents take, by part?';
		priority: 90;
		object: [self memoryEstimate];
		view: #gtPartsFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'Estimate'
			tooltip: 'Inspect the memory estimate'
			action: [:aButton | aButton phlow spawnObject: self memoryEstimate];
		actionButtonIcon: BrGlamorousVectorIcons play
			label: 'Precise'
			tooltip: 'Measure every object, in the background, and inspect the measurement'
			action: 
				[:aButton |
				GtPdfiViewSupport spawn: [self memoryMeasurement] inBackgroundFrom: aButton]
]

{ #category : 'views' }
GtPdfiDocumentDiff >> gtNoiseRulesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Noise rules';
		question: 'Which kinds of difference does this diff not report?';
		priority: 40;
		items: [noiseRules];
		column: 'Not reported' text: [:each | each description];
		column: 'Rule'
			text: [:each | each class name]
			width: 220
]

{ #category : 'views' }
GtPdfiDocumentDiff >> gtObjectsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Objects';
		question: 'Which objects differ between the two documents, and how?';
		priority: 20;
		object: [objectDiff];
		view: #gtDifferencesFor:
]

{ #category : 'views' }
GtPdfiDocumentDiff >> gtPageChangesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Page changes';
		question: 'What changed on each page: operations, change counts, categories and text?';
		priority: 31;
		items: [pageDiffs];
		column: 'Page'
			text: [:each | each number printString]
			width: 50;
		column: 'Operations'
			text: [:each | each operationsDescription]
			width: 110;
		column: 'Changes'
			text: [:each | each changesDescription]
			width: 200;
		column: 'Categories'
			text: [:each | each categoriesDescription]
			width: 260;
		column: 'Text changes' text: [:each | each textChangesDescription]
]

{ #category : 'views' }
GtPdfiDocumentDiff >> gtPagesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Pages';
		question: 'What is the diff status of each page?';
		priority: 30;
		items: [pageDiffs];
		column: 'Page'
			text: [:each | each number printString]
			width: 50;
		column: 'Status' text: [:each | each statusDescription]
]

{ #category : 'views' }
GtPdfiDocumentDiff >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'A' -> documentA.
			'B' -> documentB.
			'Objects' -> objectDiff}
					, (pageDiffs collect: [:each | ('Page ' , each number printString) -> each])
					, {'Noise rules' -> noiseRules}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Which documents, object diff, page diffs and noise rules make up this diff?';
		yourself
]

{ #category : 'memory' }
GtPdfiDocumentDiff >> memoryEstimate [
	^GtPdfiMemoryWalk new estimateDiff: self
]

{ #category : 'memory' }
GtPdfiDocumentDiff >> memoryMeasurement [
	^GtPdfiMemoryWalk new measureDiff: self
]

{ #category : 'accessing' }
GtPdfiDocumentDiff >> noiseRules [
	^noiseRules
]

{ #category : 'accessing' }
GtPdfiDocumentDiff >> objectDiff [
	^objectDiff
]

{ #category : 'initialization' }
GtPdfiDocumentDiff >> pageDiffAt: aNumber [
	"INSTRUCTIONS §8.4: pages are compared by page index"
	aNumber > documentA pages size
		ifTrue: 
			[^GtPdfiMissingPageDiff
				number: aNumber
				page: (documentB pages at: aNumber)
				description: 'only in B (' , documentB name , ')'].
	aNumber > documentB pages size
		ifTrue: 
			[^GtPdfiMissingPageDiff
				number: aNumber
				page: (documentA pages at: aNumber)
				description: 'only in A (' , documentA name , ')'].
	^GtPdfiPageDiff pageA: (documentA pages at: aNumber)
		pageB: (documentB pages at: aNumber)
]

{ #category : 'accessing' }
GtPdfiDocumentDiff >> pageDiffs [
	^pageDiffs
]

{ #category : 'printing' }
GtPdfiDocumentDiff >> printOn: aStream [
	aStream
		nextPutAll: 'diff ';
		nextPutAll: documentA name;
		nextPutAll: ' -> ';
		nextPutAll: documentB name
]

{ #category : 'initialization' }
GtPdfiDocumentDiff >> setFrom: aDocument to: anotherDocument noiseRules: aCollection [
	documentA := aDocument.
	documentB := anotherDocument.
	noiseRules := aCollection asArray.
	objectDiff := GtPdfiObjectDiff
				from: aDocument
				to: anotherDocument
				noiseRules: noiseRules.
	pageDiffs := (1 to: (aDocument pages size max: anotherDocument pages size))
				collect: [:each | self pageDiffAt: each]
]
