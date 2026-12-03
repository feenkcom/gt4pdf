"
I map object numbers to indirect objects. resolve: answers a GtPdfiMissingObject for a number I do not hold, and I can answer the objects that refer to a given one.
"
Class {
	#name : 'GtPdfiObjectTable',
	#superclass : 'Object',
	#instVars : [
		'objects'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'building' }
GtPdfiObjectTable >> at: aNumber put: anObject [
	^objects at: aNumber put: anObject
]

{ #category : 'querying' }
GtPdfiObjectTable >> includesNumber: aNumber [
	^objects includesKey: aNumber
]

{ #category : 'initialization' }
GtPdfiObjectTable >> initialize [
	super initialize.
	objects := Dictionary new
]

{ #category : 'accessing' }
GtPdfiObjectTable >> numbers [
	^objects keys asSortedCollection asArray
]

{ #category : 'accessing' }
GtPdfiObjectTable >> objects [
	^self numbers collect: [:each | objects at: each]
]

{ #category : 'printing' }
GtPdfiObjectTable >> printOn: aStream [
	aStream
		nextPutAll: 'object table (';
		print: objects size;
		nextPutAll: ' objects)'
]

{ #category : 'querying' }
GtPdfiObjectTable >> referrerCounts [
	| counts |
	counts := Dictionary new.
	objects do: 
			[:each |
			(each references collect: [:reference | reference number]) asSet
				do: [:number | counts at: number put: (counts at: number ifAbsent: [0]) + 1]].
	^counts
]

{ #category : 'querying' }
GtPdfiObjectTable >> referrersOf: anObject [
	^self objects select: 
			[:each |
			each references
				anySatisfy: [:reference | reference number = anObject number]]
]

{ #category : 'building' }
GtPdfiObjectTable >> removeNumber: aNumber [
	objects removeKey: aNumber ifAbsent: []
]

{ #category : 'querying' }
GtPdfiObjectTable >> resolve: aNumber [
	^objects at: aNumber ifAbsent: [GtPdfiMissingObject number: aNumber]
]

{ #category : 'accessing' }
GtPdfiObjectTable >> size [
	^objects size
]
