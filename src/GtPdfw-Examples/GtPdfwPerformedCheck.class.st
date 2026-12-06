"
I am an oracle check that ran: the document it examined and the mismatches it found.
"
Class {
	#name : 'GtPdfwPerformedCheck',
	#superclass : 'GtPdfwOracleCheck',
	#instVars : [
		'subject',
		'mismatches'
	],
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'instance creation' }
GtPdfwPerformedCheck class >> number: anInteger title: aString subject: anObject mismatches: aCollection [
	^self new
		setNumber: anInteger
		title: aString
		subject: anObject
		mismatches: aCollection
]

{ #category : 'testing' }
GtPdfwPerformedCheck >> isSuccess [
	^mismatches isEmpty
]

{ #category : 'accessing' }
GtPdfwPerformedCheck >> mismatches [
	^mismatches
]

{ #category : 'printing' }
GtPdfwPerformedCheck >> resultText [
	^String streamContents: 
			[:aStream |
			aStream
				nextPutAll: 'Check ';
				print: number;
				nextPutAll: ': ';
				nextPutAll: title;
				cr;
				nextPutAll: self statusText;
				cr.
			mismatches do: 
					[:each |
					aStream
						print: each;
						cr]]
]

{ #category : 'initialization' }
GtPdfwPerformedCheck >> setNumber: anInteger title: aString subject: anObject mismatches: aCollection [
	self setNumber: anInteger title: aString.
	subject := anObject.
	mismatches := aCollection asArray
]

{ #category : 'printing' }
GtPdfwPerformedCheck >> statusText [
	^self isSuccess ifTrue: ['passed'] ifFalse: ['failed']
]

{ #category : 'accessing' }
GtPdfwPerformedCheck >> subject [
	^subject
]
