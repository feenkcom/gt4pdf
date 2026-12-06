"
I am the abstract result of one oracle check: its number and what it verifies.
"
Class {
	#name : 'GtPdfwOracleCheck',
	#superclass : 'Object',
	#instVars : [
		'number',
		'title'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'views' }
GtPdfwOracleCheck >> gtResultFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Result';
		question: 'What does this check verify, and what did it find?';
		priority: 10;
		text: [self resultText]
]

{ #category : 'testing' }
GtPdfwOracleCheck >> isSuccess [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwOracleCheck >> mismatches [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwOracleCheck >> number [
	^number
]

{ #category : 'printing' }
GtPdfwOracleCheck >> printOn: aStream [
	aStream
		nextPutAll: 'check ';
		print: number;
		nextPutAll: ': ';
		nextPutAll: self statusText
]

{ #category : 'printing' }
GtPdfwOracleCheck >> resultText [
	self subclassResponsibility
]

{ #category : 'initialization' }
GtPdfwOracleCheck >> setNumber: anInteger title: aString [
	number := anInteger.
	title := aString
]

{ #category : 'printing' }
GtPdfwOracleCheck >> statusText [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwOracleCheck >> title [
	^title
]
