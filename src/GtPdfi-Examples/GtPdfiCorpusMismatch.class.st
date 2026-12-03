"
I am one fact of a corpus entry whose actual value differs from the expected one or is missing: the entry key, the fact name and both values.
"
Class {
	#name : 'GtPdfiCorpusMismatch',
	#superclass : 'Object',
	#instVars : [
		'key',
		'fact',
		'expected',
		'actual'
	],
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'instance creation' }
GtPdfiCorpusMismatch class >> key: aKey fact: aFact expected: anExpected actual: anActual [
	^self new
		setKey: aKey
		fact: aFact
		expected: anExpected
		actual: anActual
]

{ #category : 'accessing' }
GtPdfiCorpusMismatch >> actual [
	^actual
]

{ #category : 'accessing' }
GtPdfiCorpusMismatch >> expected [
	^expected
]

{ #category : 'accessing' }
GtPdfiCorpusMismatch >> fact [
	^fact
]

{ #category : 'accessing' }
GtPdfiCorpusMismatch >> key [
	^key
]

{ #category : 'printing' }
GtPdfiCorpusMismatch >> printOn: aStream [
	aStream
		nextPutAll: key;
		space;
		nextPutAll: fact;
		nextPutAll: ': expected ';
		nextPutAll: expected;
		nextPutAll: ', actual ';
		nextPutAll: actual
]

{ #category : 'initialization' }
GtPdfiCorpusMismatch >> setKey: aKey fact: aFact expected: anExpected actual: anActual [
	key := aKey.
	fact := aFact.
	expected := anExpected.
	actual := anActual
]
