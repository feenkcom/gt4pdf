"
I run the examples of the reader and the writer inside a recording of the files they write and the documents they read, read every file again with GtPdfi without a backend, and collect per feature and side the examples of each evidence level of the side. I keep the facts of each distinct file, not its bytes. Before I run, my views say that I have not run. I am slow, about 13 minutes: run me on demand (run).
"
Class {
	#name : 'GtPdfsCensus',
	#superclass : 'Object',
	#instVars : [
		'specification',
		'packageNames',
		'examples',
		'evidences',
		'duration',
		'factsByDigest',
		'usedFeatures'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsCensus class >> exampleMethodsIn: aCollection [
	"The examples the example runner runs: <gtExample> without <noTest>"
	^((aCollection flatCollect: 
			[:each |
			(self packageOrganizer packageNamed: each) methods select: 
					[:method |
					(method hasPragmaNamed: #gtExample)
						and: [(method hasPragmaNamed: #noTest) not]]])
		asSortedCollection: 
			[:a :b |
			GtPdfiValue string: a printString precedes: b printString])
			asArray
]

{ #category : 'accessing' }
GtPdfsCensus class >> examplePackageNames [
	^#('GtPdfi-Examples' 'GtPdfw-Examples')
]

{ #category : 'instance creation' }
GtPdfsCensus class >> gt4pdf [
	^self specification: GtPdfsSpecification iso32000
		packageNames: self examplePackageNames
]

{ #category : 'instance creation' }
GtPdfsCensus class >> specification: aSpecification packageNames: aCollection [
	^self new setSpecification: aSpecification packageNames: aCollection
]

{ #category : 'views' }
GtPdfsCensus >> checksTextOn: aSideSupport [
	^' ' join: ((aSideSupport evidenceLevels select: [:each | each isCheck])
				collect: [:each | '"' , each label , '" counts only ' , each verifiedText , '.'])
]

{ #category : 'running' }
GtPdfsCensus >> collectEvidences [
	"The features each example uses on each side, then the evidence of every feature; before the census runs, every evidence is empty"
	usedFeatures := IdentityDictionary new.
	specification sides do: 
			[:side |
			usedFeatures at: side
				put: (IdentityDictionary
						newFrom: (examples collect: 
									[:example |
									example
										-> (specification features select: [:each | example uses: each on: side])
												asIdentitySet]))].
	evidences := specification features
				collect: [:each | GtPdfsFeatureEvidence feature: each census: self]
]

{ #category : 'accessing' }
GtPdfsCensus >> duration [
	^duration
]

{ #category : 'accessing' }
GtPdfsCensus >> durationText [
	^duration < 1000
		ifTrue: [duration printString , ' ms']
		ifFalse: [(duration / 1000) rounded printString , ' s']
]

{ #category : 'accessing' }
GtPdfsCensus >> evidenceOf: aFeature [
	^evidences detect: [:each | each feature == aFeature]
		ifNone: [self error: 'the census has no evidence of ' , aFeature key]
]

{ #category : 'views' }
GtPdfsCensus >> evidenceView: aView on: aSideSupport priority: aNumber [
	| title view |
	title := aSideSupport sideName , ' evidence'.
	examples isEmpty
		ifTrue: [^self notRunView: aView title: title priority: aNumber].
	view := (aView columnedTree)
				title: title;
				question: 'How many examples give each kind of evidence of each feature on the '
							, aSideSupport sideName asLowercase
								, ' side, and how many features of each chapter and section have at least one such example? '
								, (self checksTextOn: aSideSupport);
				priority: aNumber;
				items: [specification chapters];
				children: [:each | each treeChildren];
				column: 'Specification'
					text: [:each | each treeLabel]
					width: 300;
				column: 'Status'
					text: [:each | each supportedTextOn: aSideSupport]
					width: 170.
	aSideSupport evidenceLevels do: 
			[:level |
			view
				column: level label
				text: [:each | each evidenceTextOf: level on: aSideSupport in: self]
				width: 140].
	^view
		send: [:each | each censusTargetIn: self];
		yourself
]

{ #category : 'accessing' }
GtPdfsCensus >> evidences [
	^evidences
]

{ #category : 'private' }
GtPdfsCensus >> example: anExample precedes: anotherExample in: aDictionary [
	| size otherSize |
	size := (aDictionary at: anExample) size.
	otherSize := (aDictionary at: anotherExample) size.
	^size < otherSize or: 
			[size = otherSize
				and: [GtPdfiValue string: anExample name precedes: anotherExample name]]
]

{ #category : 'accessing' }
GtPdfsCensus >> exampleMethods [
	^self class exampleMethodsIn: packageNames
]

{ #category : 'accessing' }
GtPdfsCensus >> examples [
	^examples
]

{ #category : 'accessing' }
GtPdfsCensus >> examplesUsing: aFeature on: aSideSupport [
	"Most focused first: the examples whose files use the fewest catalog features come first"
	| used |
	used := usedFeatures at: aSideSupport.
	^((examples select: [:each | (used at: each) includes: aFeature])
		asSortedCollection: [:a :b | self example: a precedes: b in: used]) asArray
]

{ #category : 'checks' }
GtPdfsCensus >> exercisedButNotSupportedOn: aSideSupport [
	"What the examples of the side use that its code is not found to support"
	^evidences select: 
			[:each |
			(each evidenceOn: aSideSupport) isExercised
				and: [(aSideSupport statusOf: each feature) isSupported not]]
]

{ #category : 'running' }
GtPdfsCensus >> factsOf: aByteArray [
	"Many examples write or read the same file: read each distinct file once"
	^factsByDigest at: (SHA256 hashMessage: aByteArray)
		ifAbsentPut: [GtPdfsFileFacts bytes: aByteArray]
]

{ #category : 'accessing' }
GtPdfsCensus >> failedExamples [
	^examples reject: [:each | each hasPassed]
]

{ #category : 'accessing' }
GtPdfsCensus >> featureCountOf: anEvidenceLevel on: aSideSupport [
	"How many features have at least one example of this level"
	^(evidences select: 
			[:each |
			((each evidenceOn: aSideSupport) examplesAtLevel: anEvidenceLevel class)
				notEmpty])
		size
]

{ #category : 'views' }
GtPdfsCensus >> gtExamplesFor: aView [
	<gtView>
	examples isEmpty
		ifTrue: [^self notRunView: aView title: 'Examples' priority: 20].
	^(aView columnedList)
		title: 'Examples';
		question: 'Which examples ran, slowest first, with their outcome and the files they wrote and read?';
		priority: 20;
		items: [examples asSortedCollection: [:a :b | a duration >= b duration]];
		column: 'Example' text: [:each | each name];
		column: 'Outcome'
			text: [:each | each outcomeDescription]
			width: 70;
		column: 'ms'
			text: [:each | each duration printString]
			width: 70;
		column: 'Written'
			text: [:each | each writtenFiles size printString]
			width: 60;
		column: 'Read'
			text: [:each | each readDocuments size printString]
			width: 60
]

{ #category : 'views' }
GtPdfsCensus >> gtReaderEvidenceFor: aView [
	<gtView>
	^self
		evidenceView: aView
		on: specification readerSupport
		priority: 10
]

{ #category : 'views' }
GtPdfsCensus >> gtSummaryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Summary';
		priority: 5;
		question: 'Has the census run, how long did it take, how many files did its examples write and read, and how many features have each kind of evidence?';
		items: 
				[
				{'State' -> (examples isEmpty ifTrue: [self notRunText] ifFalse: ['run']).
				'Examples' -> examples size.
				'Failed examples' -> self failedExamples size.
				'Duration' -> self durationText.
				'Written files' -> self writtenFileCount.
				'Read documents' -> self readDocumentCount.
				'Packages' -> (', ' join: packageNames)}
						, (specification sides flatCollect: 
									[:side |
									side evidenceLevels collect: 
											[:level |
											(side sideName , ': ' , level label)
												-> (self featureCountOf: level on: side)]])];
		column: 'Property'
			text: [:each | each key]
			width: 240;
		column: 'Value' text: [:each | each value gtDisplayString truncateTo: 300];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfsCensus >> gtWeaklyTestedFor: aView [
	<gtView>
	examples isEmpty
		ifTrue: [^self notRunView: aView title: 'Weakly tested' priority: 30].
	^(aView columnedList)
		title: 'Weakly tested';
		question: 'Which supported features does no example check, exercised or not? A check counts only the features it verifies: '
					, (' '
							join: (specification sides collect: [:each | self checksTextOn: each]));
		priority: 30;
		items: [self supportedWithoutCheck];
		column: 'Side'
			text: [:each | each key sideName]
			width: 60;
		column: 'Feature' text: [:each | each value feature key];
		column: 'Evidence'
			text: [:each | (each value evidenceOn: each key) summaryString]
			width: 300;
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfsCensus >> gtWriterEvidenceFor: aView [
	<gtView>
	^self
		evidenceView: aView
		on: specification writerSupport
		priority: 11
]

{ #category : 'views' }
GtPdfsCensus >> notRunText [
	^'The census has not run: send run (about 13 minutes).'
]

{ #category : 'views' }
GtPdfsCensus >> notRunView: aView title: aString priority: aNumber [
	^(aView textEditor)
		title: aString;
		priority: aNumber;
		text: [self notRunText]
]

{ #category : 'accessing' }
GtPdfsCensus >> packageNames [
	^packageNames
]

{ #category : 'printing' }
GtPdfsCensus >> printOn: aStream [
	aStream
		nextPutAll: 'Census of ';
		print: examples size;
		nextPutAll: ' examples in ';
		nextPutAll: self durationText
]

{ #category : 'accessing' }
GtPdfsCensus >> readDocumentCount [
	^examples inject: 0 into: [:sum :each | sum + each readDocuments size]
]

{ #category : 'running' }
GtPdfsCensus >> run [
	"Runs the examples in a process the user can interrupt, and waits for it; the examples stop when the wait is interrupted"
	| done process |
	done := Semaphore new.
	process := [[self runExamples] ensure: [done signal]]
				forkAt: Processor userBackgroundPriority
				named: 'gt4pdf census'.
	[done wait] ifCurtailed: [process terminate]
]

{ #category : 'running' }
GtPdfsCensus >> runExample: aMethod [
	"The files are read after the example and outside the recording, so that the census itself is not recorded"
	| recorder result exampleDuration |
	recorder := GtPdfsCensusRecorder new.
	exampleDuration := Time
				millisecondsToRun: [recorder during: [result := aMethod gtExample run]].
	^GtPdfsCensusExample
		method: aMethod
		duration: exampleDuration
		result: result
		writtenFiles: (recorder fileBytes
				collect: [:each | self writtenFile: each recorder: recorder])
		readDocuments: (recorder readings collect: 
					[:each |
					GtPdfsReadDocumentRecord facts: (self factsOf: each bytes) reading: each])
]

{ #category : 'running' }
GtPdfsCensus >> runExamples [
	self runExamples: self exampleMethods
]

{ #category : 'running' }
GtPdfsCensus >> runExamples: aCollection [
	examples := OrderedCollection new.
	duration := Time millisecondsToRun: 
					[aCollection do: [:each | examples add: (self runExample: each)]].
	factsByDigest := Dictionary new.
	self collectEvidences
]

{ #category : 'initialization' }
GtPdfsCensus >> setSpecification: aSpecification packageNames: aCollection [
	specification := aSpecification.
	packageNames := aCollection asArray.
	examples := OrderedCollection new.
	duration := 0.
	factsByDigest := Dictionary new.
	self collectEvidences
]

{ #category : 'accessing' }
GtPdfsCensus >> specification [
	^specification
]

{ #category : 'checks' }
GtPdfsCensus >> supportedButNotExercisedOn: aSideSupport [
	"Claims of the side that no example backs"
	^evidences select: 
			[:each |
			(aSideSupport statusOf: each feature) isSupported
				and: [(each evidenceOn: aSideSupport) isExercised not]]
]

{ #category : 'checks' }
GtPdfsCensus >> supportedWithoutCheck [
	"Side -> evidence of every supported feature that no example checks, exercised or not"
	^specification sides flatCollect: 
			[:side |
			(evidences select: 
					[:each |
					(side statusOf: each feature) isSupported
						and: [(each evidenceOn: side) hasCheck not]])
				collect: [:each | side -> each]]
]

{ #category : 'running' }
GtPdfsCensus >> writtenFile: aByteArray recorder: aRecorder [
	^GtPdfsWrittenFileRecord
		facts: (self factsOf: aByteArray)
		isReadBack: (aRecorder readings
				anySatisfy: [:each | each bytes = aByteArray])
		passedChecks: (aRecorder passedChecksOf: aByteArray)
]

{ #category : 'accessing' }
GtPdfsCensus >> writtenFileCount [
	^examples inject: 0 into: [:sum :each | sum + each writtenFiles size]
]
