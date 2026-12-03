"
I am the result of a corpus check for one document or diff pair: its key, the document or document diff, and the expected and actual facts as strings. I answer a GtPdfiCorpusMismatch for every expected fact whose actual value differs or is missing, and my status ok or mismatch.
"
Class {
	#name : 'GtPdfiCorpusEntry',
	#superclass : 'Object',
	#instVars : [
		'key',
		'document',
		'expected',
		'actual'
	],
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'instance creation' }
GtPdfiCorpusEntry class >> key: aKey document: aDocument expected: anExpectedDictionary actual: anActualDictionary [
	^self new
		setKey: aKey
		document: aDocument
		expected: anExpectedDictionary
		actual: anActualDictionary
]

{ #category : 'accessing' }
GtPdfiCorpusEntry >> actual [
	^actual
]

{ #category : 'accessing' }
GtPdfiCorpusEntry >> document [
	^document
]

{ #category : 'accessing' }
GtPdfiCorpusEntry >> expected [
	^expected
]

{ #category : 'views' }
GtPdfiCorpusEntry >> gtFactsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Facts';
		question: 'What are the expected and the actual values of each fact of this corpus entry?';
		priority: 10;
		items: [expected keys asSortedCollection asArray];
		column: 'Fact' text: [:each | each];
		column: 'Expected' text: [:each | expected at: each];
		column: 'Actual' text: [:each | actual at: each ifAbsent: ['missing']];
		send: [:each | document]
]

{ #category : 'accessing' }
GtPdfiCorpusEntry >> key [
	^key
]

{ #category : 'accessing' }
GtPdfiCorpusEntry >> mismatches [
	^(expected keys asSortedCollection asArray
		reject: [:each | (expected at: each) = (actual at: each ifAbsent: ['missing'])])
			collect: 
				[:each |
				GtPdfiCorpusMismatch
					key: key
					fact: each
					expected: (expected at: each)
					actual: (actual at: each ifAbsent: ['missing'])]
]

{ #category : 'printing' }
GtPdfiCorpusEntry >> printOn: aStream [
	aStream
		nextPutAll: key;
		space;
		nextPutAll: self status
]

{ #category : 'initialization' }
GtPdfiCorpusEntry >> setKey: aKey document: aDocument expected: anExpectedDictionary actual: anActualDictionary [
	key := aKey.
	document := aDocument.
	expected := anExpectedDictionary.
	actual := anActualDictionary
]

{ #category : 'accessing' }
GtPdfiCorpusEntry >> status [
	^self mismatches isEmpty ifTrue: ['ok'] ifFalse: ['mismatch']
]
