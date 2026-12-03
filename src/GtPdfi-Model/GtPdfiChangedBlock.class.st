"
I am an unmatched block of page A paired with an unmatched block of page B that starts with the same operator. I match their operations with GtPdfiMyers on their keys; in each run between two matches, a deleted operation pairs with the first remaining inserted one of the same operator as a changed operation, and the rest stay deleted or inserted.
"
Class {
	#name : 'GtPdfiChangedBlock',
	#superclass : 'GtPdfiBlockChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'diff' }
GtPdfiChangedBlock >> changesOfRun: someOperations and: otherOperations [
	"INSTRUCTIONS §8.4.3: within a run of non-same steps, a deleted operation pairs with the first inserted operation of the same operator"
	| remaining changes |
	remaining := otherOperations asOrderedCollection.
	changes := OrderedCollection new.
	someOperations do: 
			[:each |
			remaining
				detect: [:other | other name = each name]
				ifFound: 
					[:other |
					remaining remove: other.
					changes add: (each changeTo: other)]
				ifNone: [changes add: (GtPdfiDeletedOperation operation: each)]].
	^changes
		, (remaining collect: [:each | GtPdfiInsertedOperation operation: each])
]

{ #category : 'accessing' }
GtPdfiChangedBlock >> kindName [
	^'changed'
]

{ #category : 'initialization' }
GtPdfiChangedBlock >> operationChangesFrom: aBlock to: anotherBlock [
	"INSTRUCTIONS §8.4.3: Myers on the operation keys of the two blocks"
	| operations otherOperations changes previous otherPrevious |
	operations := aBlock operations.
	otherOperations := anotherBlock operations.
	changes := OrderedCollection new.
	previous := 0.
	otherPrevious := 0.
	(GtPdfiMyers from: (operations collect: [:each | each key])
		to: (otherOperations collect: [:each | each key])) matchedPairs
		do: 
			[:each |
			changes addAll: (self
						changesOfRun: (operations copyFrom: previous + 1 to: each key - 1)
						and: (otherOperations copyFrom: otherPrevious + 1 to: each value - 1)).
			changes add: (GtPdfiSameOperation from: (operations at: each key)
						to: (otherOperations at: each value)).
			previous := each key.
			otherPrevious := each value].
	changes addAll: (self changesOfRun: (operations allButFirst: previous)
				and: (otherOperations allButFirst: otherPrevious)).
	^changes
]
