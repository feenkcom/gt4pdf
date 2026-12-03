"
I check a corpus with the mutool backend at raster scale 0: I build its documents, or the diffs of its pairs keyed A -> B, and compare actual with expected facts, one GtPdfiCorpusEntry each. From phase 2 on I add the operator cross-check findings, from phase 3 per-source event, glyph and unattributed unit counts and the unrendered units, from phase 5 the page 1 change categories of a pair. Without mutool I check nothing.
"
Class {
	#name : 'GtPdfiCorpusCheck',
	#superclass : 'Object',
	#instVars : [
		'corpus',
		'phase',
		'backendAvailable',
		'results'
	],
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'instance creation' }
GtPdfiCorpusCheck class >> corpus: aCorpus phase: aNumber keys: aCollection [
	^self new setCorpus: aCorpus phase: aNumber keys: aCollection
]

{ #category : 'instance creation' }
GtPdfiCorpusCheck class >> corpus: aCorpus phase: aNumber pairs: aDictionary [
	"INSTRUCTIONS §11.3: from phase 4 on, pairs of corpus documents keyed 'A -> B'"
	^self new setCorpus: aCorpus phase: aNumber pairs: aDictionary
]

{ #category : 'checking' }
GtPdfiCorpusCheck class >> countsString: aDictionary [
	^', ' join: (aDictionary keys asSortedCollection asArray
				collect: [:each | each , ' ' , (aDictionary at: each) printString])
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> actualFactsOf: aDocument [
	| dump facts |
	dump := aDocument dump.
	dump isPresent
		ifFalse: 
			[^(Dictionary new)
				at: 'backend' put: aDocument findings printString;
				yourself].
	facts := (Dictionary new)
				at: 'byteSize' put: (self factString: dump byteSize);
				at: 'byteSize (scan)' put: (self factString: aDocument scan file size);
				at: 'pdfVersion' put: (self factString: dump pdfVersion printString);
				at: 'pageCount' put: (self factString: dump pageCount);
				at: 'repaired' put: (self factString: dump repaired);
				at: 'objectCount' put: (self factString: dump objectCount);
				at: 'scanFindings'
					put: (self countsString: (self scanCheckCountsOf: aDocument scan));
				yourself.
	self includesCrossCheckFacts
		ifTrue: 
			[facts at: 'operatorCrossCheckFindings'
				put: (aDocument findingsOfClass: GtPdfiOperatorCrossCheckFinding) size
						printString].
	self includesAttributionFacts
		ifTrue: 
			[facts at: 'unrenderedUnits'
				put: (self unrenderedUnitCountOf: aDocument) printString.
			self addActualSourceFactsOf: aDocument to: facts].
	^facts
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> actualFactsOfDiff: aDocumentDiff [
	"EXPECTED-FACTS: the object differences with the default noise rules, and the content diff of page 1"
	| facts content |
	facts := Dictionary new.
	facts at: 'objectDifferences'
		put: aDocumentDiff objectDiff differences size printString.
	aDocumentDiff objectDiff differences
		do: [:each | facts at: 'object ' , each path put: each change summary].
	content := aDocumentDiff pageDiffs first contentDiff.
	facts
		at: 'page 1 operations'
			put: content operationsA size printString , ' -> '
					, content operationsB size printString;
		at: 'page 1 top-level blocks'
			put: content blocksA size printString , ' -> '
					, content blocksB size printString;
		at: 'page 1 moved blocks'
			put: (', '
					join: (content movedBlocks collect: [:each | self movedBlockFact: each]));
		at: 'page 1 changed operations'
			put: (self operatorCountsOf: content changedOperations);
		at: 'page 1 deleted operations'
			put: (self operatorCountsOf: content deletedOperations);
		at: 'page 1 inserted operations'
			put: (self operatorCountsOf: content insertedOperations).
	"INSTRUCTIONS §14.7: phase 5 adds the change categories of page 1"
	self includesChangeCategoryFacts
		ifTrue: 
			[facts at: 'page 1 change categories'
				put: (self countsString: (self categoryCountsOf: content))].
	^facts
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> addActualSourceFactsOf: aDocument to: aFacts [
	aDocument pages do: 
			[:page |
			aFacts at: (self pageFactKey: page number fact: 'sources')
				put: page rendering sourceRenderings size printString.
			page rendering sourceRenderings withIndexDo: 
					[:sourceRendering :index |
					aFacts
						at: (self
									sourceFactKey: page number
									index: index
									fact: 'eventCounts')
							put: (self countsString: sourceRendering sourceDump eventCounts);
						at: (self
									sourceFactKey: page number
									index: index
									fact: 'glyphCount')
							put: (self factString: sourceRendering sourceDump glyphs size);
						at: (self
									sourceFactKey: page number
									index: index
									fact: 'unattributedUnits')
							put: (self factString: sourceRendering attribution unattributed size)]]
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> addExpectedSourceFactsFrom: aDictionary to: aFacts [
	(aDictionary at: 'pages') do: 
			[:page |
			aFacts at: (self pageFactKey: (page at: 'number') fact: 'sources')
				put: (page at: 'sources') size printString.
			(page at: 'sources') withIndexDo: 
					[:source :index |
					aFacts
						at: (self
									sourceFactKey: (page at: 'number')
									index: index
									fact: 'eventCounts')
							put: (self countsString: (source at: 'eventCounts'));
						at: (self
									sourceFactKey: (page at: 'number')
									index: index
									fact: 'glyphCount')
							put: (self factString: (source at: 'glyphCount'));
						at: (self
									sourceFactKey: (page at: 'number')
									index: index
									fact: 'unattributedUnits')
							put: (self factString: (source at: 'unattributedUnits'))]]
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> categoryCountsOf: aContentDiff [
	| counts |
	counts := Dictionary new.
	aContentDiff changeCategories
		do: [:each | counts at: each name put: each size].
	^counts
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> countsString: aDictionary [
	^self class countsString: aDictionary
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> documentFor: aKey backend: aBackend [
	^GtPdfiDocument
		bytes: (corpus bytesOf: aKey)
		name: aKey
		backend: aBackend
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> entryFor: aKey facts: aDictionary backend: aBackend [
	| document |
	document := self documentFor: aKey backend: aBackend.
	^GtPdfiCorpusEntry
		key: aKey
		document: document
		expected: (self expectedFactsFrom: aDictionary)
		actual: (self actualFactsOf: document)
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> expectedFactsFrom: aDictionary [
	| facts |
	facts := (Dictionary new)
				at: 'byteSize' put: (self factString: (aDictionary at: 'byteSize'));
				at: 'byteSize (scan)' put: (self factString: (aDictionary at: 'byteSize'));
				at: 'pdfVersion' put: (self factString: (aDictionary at: 'pdfVersion'));
				at: 'pageCount' put: (self factString: (aDictionary at: 'pageCount'));
				at: 'repaired' put: (self factString: (aDictionary at: 'repaired'));
				at: 'objectCount' put: (self factString: (aDictionary at: 'objectCount'));
				at: 'scanFindings'
					put: (self countsString: (aDictionary at: 'scanFindings'));
				yourself.
	"INSTRUCTIONS §11.3: phase 2 adds that no page has an operator cross-check difference"
	self includesCrossCheckFacts
		ifTrue: [facts at: 'operatorCrossCheckFindings' put: '0'].
	"INSTRUCTIONS §7.5, §11.3: phase 3 adds the facts of every source, and that no expected unit is unrendered"
	self includesAttributionFacts
		ifTrue: 
			[facts at: 'unrenderedUnits' put: '0'.
			self addExpectedSourceFactsFrom: aDictionary to: facts].
	^facts
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> expectedPairFactsFrom: aDictionary [
	"INSTRUCTIONS §11.3: the operator and category counts of a pair are counts, like the scanFindings of a document; §14.7: the change categories are a fact from phase 5 on"
	| facts |
	facts := Dictionary new.
	aDictionary keysAndValuesDo: [:key :value | facts at: key put: value].
	self pairCountKeys do: 
			[:each |
			aDictionary at: each
				ifPresent: [:counts | facts at: each put: (self countsString: counts)]].
	self includesChangeCategoryFacts
		ifFalse: [facts removeKey: 'page 1 change categories' ifAbsent: []].
	^facts
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> factString: aJsonValue [
	"Facts are compared as JSON text, so the JSON values need no type checks"
	^STONJSON toString: aJsonValue
]

{ #category : 'views' }
GtPdfiCorpusCheck >> gtDocumentsFor: aView [
	<gtView>
	backendAvailable
		ifFalse: 
			[^(aView textEditor)
				title: 'Documents';
				question: 'Which corpus documents or pairs were checked, and how many mismatches does each have?';
				priority: 10;
				text: ['The mutool executable is not available: no document was checked.']].
	^(aView columnedList)
		title: 'Documents';
		question: 'Which corpus documents or pairs were checked, and how many mismatches does each have?';
		priority: 10;
		items: [results];
		column: 'Key' text: [:each | each key];
		column: 'Status'
			text: [:each | each status]
			width: 80;
		column: 'Mismatches'
			text: [:each | each mismatches size printString]
			width: 80
]

{ #category : 'views' }
GtPdfiCorpusCheck >> gtMismatchesFor: aView [
	<gtView>
	backendAvailable
		ifFalse: 
			[^(aView textEditor)
				title: 'Mismatches';
				question: 'Which facts differ from the expected corpus facts, and what are the expected and actual values?';
				priority: 20;
				text: ['The mutool executable is not available: no fact was checked.']].
	^(aView columnedList)
		title: 'Mismatches';
		question: 'Which facts differ from the expected corpus facts, and what are the expected and actual values?';
		priority: 20;
		items: [self mismatches];
		column: 'Key' text: [:each | each key];
		column: 'Fact' text: [:each | each fact];
		column: 'Expected' text: [:each | each expected];
		column: 'Actual' text: [:each | each actual]
]

{ #category : 'testing' }
GtPdfiCorpusCheck >> includesAttributionFacts [
	^phase >= 3
]

{ #category : 'testing' }
GtPdfiCorpusCheck >> includesChangeCategoryFacts [
	^phase >= 5
]

{ #category : 'testing' }
GtPdfiCorpusCheck >> includesCrossCheckFacts [
	^phase >= 2
]

{ #category : 'testing' }
GtPdfiCorpusCheck >> isBackendAvailable [
	^backendAvailable
]

{ #category : 'accessing' }
GtPdfiCorpusCheck >> mismatches [
	^results flatCollect: [:each | each mismatches]
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> movedBlockFact: aMovedBlock [
	^aMovedBlock blockA firstIndex printString , '-'
		, aMovedBlock blockA lastIndex printString , ' -> '
		, aMovedBlock blockB firstIndex printString , '-'
		, aMovedBlock blockB lastIndex printString
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> operatorCountsOf: aCollection [
	| counts |
	counts := Dictionary new.
	aCollection do: 
			[:each |
			counts at: each operatorName
				put: (counts at: each operatorName ifAbsent: [0]) + 1].
	^self countsString: counts
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> pageFactKey: aNumber fact: aString [
	^'page ' , aNumber printString , ' ' , aString
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> pairCountKeys [
	"The pair facts that are counts per operator or per category, written as countsString:"
	^#('page 1 changed operations' 'page 1 deleted operations' 'page 1 inserted operations' 'page 1 change categories')
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> pairEntryFor: aKey facts: aDictionary backend: aBackend [
	| separator diff |
	separator := aKey indexOfSubCollection: ' -> '.
	diff := GtPdfiDocumentDiff
				from: (self documentFor: (aKey copyFrom: 1 to: separator - 1)
						backend: aBackend)
				to: (self documentFor: (aKey copyFrom: separator + 4 to: aKey size)
						backend: aBackend).
	^GtPdfiCorpusEntry
		key: aKey
		document: diff
		expected: (self expectedPairFactsFrom: aDictionary)
		actual: (self actualFactsOfDiff: diff)
]

{ #category : 'accessing' }
GtPdfiCorpusCheck >> phase [
	^phase
]

{ #category : 'printing' }
GtPdfiCorpusCheck >> printOn: aStream [
	backendAvailable
		ifFalse: 
			[^aStream nextPutAll: 'corpus check phase ' , phase printString
						, ': backend unavailable'].
	aStream
		nextPutAll: 'corpus check phase ';
		print: phase;
		nextPutAll: ': ';
		print: results size;
		nextPutAll: ' documents, ';
		print: self mismatches size;
		nextPutAll: ' mismatches'
]

{ #category : 'accessing' }
GtPdfiCorpusCheck >> results [
	^results
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> scanCheckClassNames [
	^#('GtPdfiXrefOffsetDriftFinding' 'GtPdfiStartxrefMismatchFinding' 'GtPdfiNonStandardXrefRowFinding' 'GtPdfiNonStandardStreamEolFinding' 'GtPdfiStreamLengthFinding')
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> scanCheckCountsOf: aScan [
	| counts |
	counts := Dictionary new.
	aScan findings do: 
			[:each |
			| className |
			className := each class name asString.
			(self scanCheckClassNames includes: className)
				ifTrue: [counts at: className put: (counts at: className ifAbsent: [0]) + 1]].
	^counts
]

{ #category : 'initialization' }
GtPdfiCorpusCheck >> setCorpus: aCorpus phase: aNumber keys: aCollection [
	| backend facts |
	corpus := aCorpus.
	phase := aNumber.
	backend := GtPdfiMutoolBackend rasterScale: 0.
	backendAvailable := backend isAvailable.
	facts := corpus facts.
	results := backendAvailable
				ifTrue: 
					[aCollection collect: 
							[:each |
							self
								entryFor: each
								facts: (facts at: each)
								backend: backend]]
				ifFalse: [#()]
]

{ #category : 'initialization' }
GtPdfiCorpusCheck >> setCorpus: aCorpus phase: aNumber pairs: aDictionary [
	| backend |
	corpus := aCorpus.
	phase := aNumber.
	backend := GtPdfiMutoolBackend rasterScale: 0.
	backendAvailable := backend isAvailable.
	results := backendAvailable
				ifTrue: 
					[aDictionary keys asSortedCollection asArray collect: 
							[:each |
							self
								pairEntryFor: each
								facts: (aDictionary at: each)
								backend: backend]]
				ifFalse: [#()]
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> sourceFactKey: aPageNumber index: anIndex fact: aString [
	^'page ' , aPageNumber printString , ' source ' , anIndex printString
		, ' ' , aString
]

{ #category : 'checking' }
GtPdfiCorpusCheck >> unrenderedUnitCountOf: aDocument [
	^aDocument pages inject: 0
		into: 
			[:sum :page |
			page rendering sourceRenderings inject: sum
				into: [:pageSum :each | pageSum + each attribution unrendered size]]
]
