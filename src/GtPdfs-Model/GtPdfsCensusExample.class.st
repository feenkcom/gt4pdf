"
I am an example run by a census: its outcome, duration and the files it wrote and read. My Result view runs it again.
"
Class {
	#name : 'GtPdfsCensusExample',
	#superclass : 'Object',
	#instVars : [
		'method',
		'duration',
		'hasPassed',
		'outcomeDescription',
		'writtenFiles',
		'readDocuments'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsCensusExample class >> method: aMethod duration: anInteger result: anExampleResult writtenFiles: aCollection readDocuments: anotherCollection [
	^self new
		setMethod: aMethod
		duration: anInteger
		result: anExampleResult
		writtenFiles: aCollection
		readDocuments: anotherCollection
]

{ #category : 'accessing' }
GtPdfsCensusExample >> duration [
	^duration
]

{ #category : 'accessing' }
GtPdfsCensusExample >> exampleResult [
	"Run again: the census keeps only the facts of the files, not the results"
	^method gtExample run
]

{ #category : 'views' }
GtPdfsCensusExample >> gtResultFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[| result |
			result := self exampleResult.

			{'Outcome in the census' -> outcomeDescription.
			'Duration in the census (ms)' -> duration.
			'Written files' -> writtenFiles size.
			'Read documents' -> readDocuments size.
			'Result of a new run' -> result.
			'Value of a new run' -> result returnValue}]
		on: aView
		title: 'Result'
		priority: 5)
		question: 'How did this example do in the census, and what does it answer when it runs again?';
		yourself
]

{ #category : 'views' }
GtPdfsCensusExample >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'What does this example do?';
		priority: 10;
		object: [method];
		view: #gtSourceFor:
]

{ #category : 'accessing' }
GtPdfsCensusExample >> hasPassed [
	^hasPassed
]

{ #category : 'accessing' }
GtPdfsCensusExample >> method [
	^method
]

{ #category : 'accessing' }
GtPdfsCensusExample >> name [
	^method methodClass name , '>>' , method selector
]

{ #category : 'accessing' }
GtPdfsCensusExample >> outcomeDescription [
	^outcomeDescription
]

{ #category : 'printing' }
GtPdfsCensusExample >> printOn: aStream [
	aStream
		nextPutAll: self name;
		nextPutAll: ' (';
		nextPutAll: outcomeDescription;
		nextPutAll: ')'
]

{ #category : 'accessing' }
GtPdfsCensusExample >> readDocuments [
	^readDocuments
]

{ #category : 'initialization' }
GtPdfsCensusExample >> setMethod: aMethod duration: anInteger result: anExampleResult writtenFiles: aCollection readDocuments: anotherCollection [
	method := aMethod.
	duration := anInteger.
	hasPassed := anExampleResult isSuccess.
	outcomeDescription := anExampleResult isSuccess
				ifTrue: ['passed']
				ifFalse: [anExampleResult isFailure ifTrue: ['failed'] ifFalse: ['error']].
	writtenFiles := aCollection asArray.
	readDocuments := anotherCollection asArray
]

{ #category : 'testing' }
GtPdfsCensusExample >> uses: aFeature on: aSideSupport [
	^(aSideSupport recordsOf: self)
		anySatisfy: [:each | aFeature isUsedBy: each usage]
]

{ #category : 'accessing' }
GtPdfsCensusExample >> writtenFiles [
	^writtenFiles
]
