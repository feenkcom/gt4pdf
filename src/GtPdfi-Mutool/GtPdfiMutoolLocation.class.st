"
I am an abstract place where the mutool executable may be found. Subclasses answer the executable and a priority; the class side answers the executable of the first present location by ascending priority, or of the first location when none is present.
"
Class {
	#name : 'GtPdfiMutoolLocation',
	#superclass : 'Object',
	#category : 'GtPdfi-Mutool',
	#package : 'GtPdfi-Mutool'
}

{ #category : 'accessing' }
GtPdfiMutoolLocation class >> executable [
	"The first location where mutool exists; without one the first location, so that the backend reports where mutool was expected. The locations are the subclasses, so another package adds its own by subclassing"
	| locations |
	locations := (self subclasses collect: [:each | each new])
				asSortedCollection: [:a :b | a priority <= b priority].
	^(locations detect: [:each | each isPresent] ifNone: [locations first])
		executable
]

{ #category : 'accessing' }
GtPdfiMutoolLocation >> executable [
	"A FileReference"
	^self subclassResponsibility
]

{ #category : 'testing' }
GtPdfiMutoolLocation >> isPresent [
	^self executable exists
]

{ #category : 'accessing' }
GtPdfiMutoolLocation >> priority [
	"Lower is tried first"
	^self subclassResponsibility
]
