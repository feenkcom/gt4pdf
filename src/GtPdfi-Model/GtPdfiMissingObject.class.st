"
I stand for an object number that is not in an object table. I answer GtPdfiNull absent as value, no references or referrers, no range, revision or location, and an empty table, so callers need no nil checks.
"
Class {
	#name : 'GtPdfiMissingObject',
	#superclass : 'Object',
	#instVars : [
		'number'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMissingObject class >> number: aNumber [
	^self new setNumber: aNumber
]

{ #category : 'accessing' }
GtPdfiMissingObject >> generation [
	^0
]

{ #category : 'views' }
GtPdfiMissingObject >> gtDescriptionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'Object ' , number printString
				, ' is not in the object table.'
		on: aView
		title: 'Description'
		priority: 10)
		question: 'Which object number is missing from the object table?';
		yourself
]

{ #category : 'testing' }
GtPdfiMissingObject >> isMissing [
	^true
]

{ #category : 'testing' }
GtPdfiMissingObject >> isStream [
	^false
]

{ #category : 'accessing' }
GtPdfiMissingObject >> kindName [
	^'missing'
]

{ #category : 'accessing' }
GtPdfiMissingObject >> location [
	^GtPdfiNoLocation new
]

{ #category : 'accessing' }
GtPdfiMissingObject >> number [
	^number
]

{ #category : 'printing' }
GtPdfiMissingObject >> printOn: aStream [
	aStream
		nextPutAll: 'missing object ';
		print: number
]

{ #category : 'accessing' }
GtPdfiMissingObject >> range [
	^GtPdfiNoRange new
]

{ #category : 'querying' }
GtPdfiMissingObject >> references [
	^#()
]

{ #category : 'querying' }
GtPdfiMissingObject >> referrers [
	^#()
]

{ #category : 'accessing' }
GtPdfiMissingObject >> revision [
	^GtPdfiNoRevision new
]

{ #category : 'initialization' }
GtPdfiMissingObject >> setNumber: aNumber [
	number := aNumber
]

{ #category : 'accessing' }
GtPdfiMissingObject >> table [
	^GtPdfiObjectTable new
]

{ #category : 'accessing' }
GtPdfiMissingObject >> value [
	^GtPdfiNull absent
]
