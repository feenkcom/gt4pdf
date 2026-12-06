"
I am one difference the oracle found: what was checked, the expected and the actual value, and the object concerned.
"
Class {
	#name : 'GtPdfwOracleMismatch',
	#superclass : 'Object',
	#instVars : [
		'checkNumber',
		'description',
		'expected',
		'actual',
		'subject'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'instance creation' }
GtPdfwOracleMismatch class >> check: anInteger description: aString expected: anExpectedObject actual: anActualObject subject: anObject [
	^self new
		setCheck: anInteger
		description: aString
		expected: anExpectedObject
		actual: anActualObject
		subject: anObject
]

{ #category : 'accessing' }
GtPdfwOracleMismatch >> actual [
	^actual
]

{ #category : 'accessing' }
GtPdfwOracleMismatch >> checkNumber [
	^checkNumber
]

{ #category : 'accessing' }
GtPdfwOracleMismatch >> description [
	^description
]

{ #category : 'accessing' }
GtPdfwOracleMismatch >> expected [
	^expected
]

{ #category : 'printing' }
GtPdfwOracleMismatch >> printOn: aStream [
	aStream
		nextPutAll: description;
		nextPutAll: ': expected ';
		nextPutAll: expected gtDisplayString;
		nextPutAll: ', actual ';
		nextPutAll: actual gtDisplayString
]

{ #category : 'initialization' }
GtPdfwOracleMismatch >> setCheck: anInteger description: aString expected: anExpectedObject actual: anActualObject subject: anObject [
	checkNumber := anInteger.
	description := aString.
	expected := anExpectedObject.
	actual := anActualObject.
	subject := anObject
]

{ #category : 'accessing' }
GtPdfwOracleMismatch >> subject [
	^subject
]
