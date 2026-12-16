"
I represent an indirect reference, n g R. I resolve to my target through the object table of my owner; a diff never compares reference numbers, only the objects reached through them.
"
Class {
	#name : 'GtPdfiReference',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'number',
		'generation'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiReference class >> number: aNumber [
	^self
		number: aNumber
		generation: 0
		range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiReference class >> number: aNumber generation: aGeneration range: aRange [
	^self new setNumber: aNumber generation: aGeneration range: aRange
]

{ #category : 'annotations' }
GtPdfiReference >> addAnnotationAt: anIndex on: aPage to: aCollection [
	| object |
	object := self referencedObject.
	object isMissing
		ifFalse: 
			[aCollection add: (GtPdfiAnnotation
						page: aPage
						object: object
						dictionary: object value
						annotsIndex: anIndex)]
]

{ #category : 'diff' }
GtPdfiReference >> addFirstPathIn: aDictionary to: aCollection [
	aDictionary at: number ifPresent: [:path | aCollection add: path]
]

{ #category : 'diff' }
GtPdfiReference >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithReference: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiReference >> diffWithReference: aReference at: aPath in: anObjectDiff [
	"INSTRUCTIONS §8.2: object numbers are never compared"
]

{ #category : 'accessing' }
GtPdfiReference >> generation [
	^generation
]

{ #category : 'diff' }
GtPdfiReference >> isSharedIn: aDictionary [
	^aDictionary includesKey: number
]

{ #category : 'accessing' }
GtPdfiReference >> kindName [
	^'reference'
]

{ #category : 'scanning' }
GtPdfiReference >> lengthIn: aScanner before: anOffset [
	^aScanner
		indirectLengthNumber: number
		generation: generation
		before: anOffset
]

{ #category : 'accessing' }
GtPdfiReference >> number [
	^number
]

{ #category : 'views' }
GtPdfiReference >> objectTreeChildren [
	^self resolved treeChildren
]

{ #category : 'querying' }
GtPdfiReference >> parameterIntegerOr: anInteger ifInvalid: aBlock [
	^(self resolvedIfMissing: [^aBlock value]) parameterIntegerOr: anInteger
		ifInvalid: aBlock
]

{ #category : 'printing' }
GtPdfiReference >> printPdfOn: aStream [
	aStream
		print: number;
		space;
		print: generation;
		nextPutAll: ' R'
]

{ #category : 'diff' }
GtPdfiReference >> recordFirstVisitIn: aDictionary at: aPath [
	aDictionary at: number put: aPath
]

{ #category : 'querying' }
GtPdfiReference >> referencedObject [
	^self target
]

{ #category : 'enumerating' }
GtPdfiReference >> referencesDo: aBlock [
	aBlock value: self
]

{ #category : 'accessing' }
GtPdfiReference >> resolved [
	^self target value
]

{ #category : 'querying' }
GtPdfiReference >> resolvedIfMissing: aBlock [
	| object |
	object := self target.
	^object isMissing ifTrue: [aBlock value] ifFalse: [object value]
]

{ #category : 'initialization' }
GtPdfiReference >> setNumber: aNumber generation: aGeneration range: aRange [
	self setRange: aRange.
	number := aNumber.
	generation := aGeneration
]

{ #category : 'diff' }
GtPdfiReference >> sharingDescriptionIn: aDictionary [
	^aDictionary
		at: number
		ifPresent: [:path | 'same object as ' , path]
		ifAbsent: ['not shared']
]

{ #category : 'accessing' }
GtPdfiReference >> spawnTarget [
	^self target
]

{ #category : 'accessing' }
GtPdfiReference >> target [
	^self table resolve: number
]
