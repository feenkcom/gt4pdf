"
I am the evidence of one feature on one side: for each evidence level of the side, the examples that give it, most focused first. hasCheck says whether a check verifies the feature.
"
Class {
	#name : 'GtPdfsEvidence',
	#superclass : 'Object',
	#instVars : [
		'side',
		'levels'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsEvidence class >> feature: aFeature side: aSideSupport census: aCensus [
	^self new setSide: aSideSupport
		levels: (aSideSupport evidenceLevels
				collect: [:each | each -> (each examplesOf: aFeature on: aSideSupport in: aCensus)])
]

{ #category : 'accessing' }
GtPdfsEvidence >> entries [
	"Evidence level -> example, for the views"
	^levels
		flatCollect: [:each | each value collect: [:example | each key -> example]]
]

{ #category : 'accessing' }
GtPdfsEvidence >> examplesAtLevel: anEvidenceLevelClass [
	"A level of the other side has no example"
	^levels
		detect: [:each | each key class = anEvidenceLevelClass]
		ifFound: [:each | each value]
		ifNone: [#()]
]

{ #category : 'accessing' }
GtPdfsEvidence >> exercising [
	"The examples that exercise the feature, most focused first"
	^self examplesAtLevel: GtPdfsExercisedLevel
]

{ #category : 'testing' }
GtPdfsEvidence >> hasCheck [
	^levels anySatisfy: [:each | each key isCheck and: [each value notEmpty]]
]

{ #category : 'testing' }
GtPdfsEvidence >> isExercised [
	^self exercising notEmpty
]

{ #category : 'printing' }
GtPdfsEvidence >> printOn: aStream [
	aStream
		nextPutAll: side sideName;
		nextPutAll: ' evidence ';
		nextPutAll: self summaryString
]

{ #category : 'initialization' }
GtPdfsEvidence >> setSide: aSideSupport levels: aCollection [
	side := aSideSupport.
	levels := aCollection asArray
]

{ #category : 'accessing' }
GtPdfsEvidence >> side [
	^side
]

{ #category : 'accessing' }
GtPdfsEvidence >> summaryString [
	| used |
	used := levels select: [:each | each value notEmpty].
	^used isEmpty
		ifTrue: ['no example']
		ifFalse: 
			[', ' join: (used
						collect: [:each | each value size printString , ' ' , each key label])]
]
