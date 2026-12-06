"
I am the result of the oracle: one check result per check that ran, and whether they all passed.
"
Class {
	#name : 'GtPdfwOracleResult',
	#superclass : 'Object',
	#instVars : [
		'checks'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'instance creation' }
GtPdfwOracleResult class >> checks: aCollection [
	^self new setChecks: aCollection asArray
]

{ #category : 'accessing' }
GtPdfwOracleResult >> checkNumbered: anInteger [
	^checks detect: [:each | each number = anInteger]
]

{ #category : 'accessing' }
GtPdfwOracleResult >> checks [
	^checks
]

{ #category : 'views' }
GtPdfwOracleResult >> gtChecksFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Checks';
		question: 'Which oracle checks ran on these bytes, and did each pass?';
		priority: 10;
		items: [checks];
		column: 'Check'
			text: [:each | each number]
			width: 50;
		column: 'Result'
			text: [:each | each statusText]
			width: 70;
		column: 'Mismatches'
			text: [:each | each mismatches size]
			width: 80;
		column: 'What it checks' text: [:each | each title]
]

{ #category : 'views' }
GtPdfwOracleResult >> gtMismatchesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Mismatches';
		question: 'Where do the written bytes differ from what the oracle expects?';
		priority: 20;
		items: [self mismatches];
		column: 'Check'
			text: [:each | each checkNumber]
			width: 50;
		column: 'What' text: [:each | each description];
		column: 'Expected' text: [:each | each expected gtDisplayString];
		column: 'Actual' text: [:each | each actual gtDisplayString]
]

{ #category : 'testing' }
GtPdfwOracleResult >> isSuccess [
	^checks allSatisfy: [:each | each isSuccess]
]

{ #category : 'accessing' }
GtPdfwOracleResult >> mismatches [
	^checks flatCollect: [:each | each mismatches]
]

{ #category : 'printing' }
GtPdfwOracleResult >> printOn: aStream [
	aStream
		nextPutAll: 'oracle: ';
		nextPutAll: (self isSuccess ifTrue: ['passed'] ifFalse: ['failed']);
		nextPutAll: ' (checks '.
	checks do: [:each | aStream print: each number]
		separatedBy: [aStream space].
	aStream nextPut: $)
]

{ #category : 'initialization' }
GtPdfwOracleResult >> setChecks: anArray [
	checks := anArray
]
