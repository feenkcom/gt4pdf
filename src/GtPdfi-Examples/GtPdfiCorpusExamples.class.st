"
I hold examples that run GtPdfiCorpusCheck over the GtPdfiFileCorpus, phases 1 to 3 on its documents and phases 4 and 5 on its diff pairs, and assert that no fact mismatches. Without the mutool executable they assert nothing.
"
Class {
	#name : 'GtPdfiCorpusExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiCorpusExamples >> assertNoMismatches: aCheck [
	aCheck isBackendAvailable ifFalse: [^aCheck].
	self assert: aCheck mismatches isEmpty
		description: [aCheck mismatches printString].
	^aCheck
]

{ #category : 'support' }
GtPdfiCorpusExamples >> corpus [
	^GtPdfiFileCorpus new
]

{ #category : 'examples' }
GtPdfiCorpusExamples >> corpusPhase1 [
	"INSTRUCTIONS §11.3: the 22 documents of the corpus"
	<gtExample>
	| check |
	check := GtPdfiCorpusCheck
				corpus: self corpus
				phase: 1
				keys: self corpus keys.
	check isBackendAvailable
		ifTrue: [self assert: check results size equals: 22].
	^self assertNoMismatches: check
]

{ #category : 'examples' }
GtPdfiCorpusExamples >> corpusPhase2 [
	<gtExample>
	| check |
	check := GtPdfiCorpusCheck
				corpus: self corpus
				phase: 2
				keys: self corpus keys.
	check isBackendAvailable
		ifTrue: 
			[self assert: check results size equals: 22.
			self assert: (check results inject: 0
						into: [:sum :each | sum + each document pages size])
				equals: 33].
	^self assertNoMismatches: check
]

{ #category : 'examples' }
GtPdfiCorpusExamples >> corpusPhase3 [
	"INSTRUCTIONS §7.5: the corpus has 8098 rendered units, 28 of them unattributed (the two appearances MuPDF synthesizes in c07)"
	<gtExample>
	| check units |
	check := GtPdfiCorpusCheck
				corpus: self corpus
				phase: 3
				keys: self corpus keys.
	check isBackendAvailable
		ifTrue: 
			[units := check results flatCollect: 
							[:each |
							each document pages flatCollect: [:page | page rendering sourceRenderings]].
			self assert: check results size equals: 22.
			self
				assert: (units inject: 0 into: [:sum :each | sum + each actualUnits size])
				equals: 8098.
			self assert: (units inject: 0
						into: [:sum :each | sum + each attribution unattributed size])
				equals: 28].
	^self assertNoMismatches: check
]

{ #category : 'examples' }
GtPdfiCorpusExamples >> corpusPhase4 [
	"INSTRUCTIONS §11.3: the pair facts of the corpus"
	<gtExample>
	| check |
	check := GtPdfiCorpusCheck
				corpus: self corpus
				phase: 4
				pairs: self corpus pairFacts.
	check isBackendAvailable
		ifTrue: [self assert: check results size equals: 4].
	^self assertNoMismatches: check
]

{ #category : 'examples' }
GtPdfiCorpusExamples >> corpusPhase5 [
	"INSTRUCTIONS §14.7: the pairs whose facts include the change categories of page 1"
	<gtExample>
	| check |
	check := GtPdfiCorpusCheck
				corpus: self corpus
				phase: 5
				pairs: (self corpus pairFacts
						select: [:each | each includesKey: 'page 1 change categories']).
	check isBackendAvailable
		ifTrue: [self assert: check results size equals: 4].
	^self assertNoMismatches: check
]
