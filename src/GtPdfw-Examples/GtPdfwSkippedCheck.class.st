"
I am an oracle check that could not run, for example because mutool is not available; I count as passed and say why I did not run.
"
Class {
	#name : 'GtPdfwSkippedCheck',
	#superclass : 'GtPdfwOracleCheck',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'instance creation' }
GtPdfwSkippedCheck class >> number: anInteger title: aString reason: aReasonString [
	^self new setNumber: anInteger title: aString reason: aReasonString
]

{ #category : 'testing' }
GtPdfwSkippedCheck >> isSuccess [
	^true
]

{ #category : 'accessing' }
GtPdfwSkippedCheck >> mismatches [
	^#()
]

{ #category : 'accessing' }
GtPdfwSkippedCheck >> reason [
	^reason
]

{ #category : 'printing' }
GtPdfwSkippedCheck >> resultText [
	^'Check ' , number printString , ': ' , title , String cr , reason
]

{ #category : 'initialization' }
GtPdfwSkippedCheck >> setNumber: anInteger title: aString reason: aReasonString [
	self setNumber: anInteger title: aString.
	reason := aReasonString
]

{ #category : 'printing' }
GtPdfwSkippedCheck >> statusText [
	^'not run'
]
