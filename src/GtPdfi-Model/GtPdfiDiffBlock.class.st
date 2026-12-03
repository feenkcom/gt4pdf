"
I am a top-level block of the operations of a page as the content diff sees it: a single operation, or an opener (q, BT, BMC or BDC) with every operation up to the closer that brings one depth, shared by all opener types, back to zero; an unbalanced block runs to the end. My key joins the keys of my operations with line feeds.
"
Class {
	#name : 'GtPdfiDiffBlock',
	#superclass : 'Object',
	#instVars : [
		'operations',
		'key'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDiffBlock class >> blocksOf: aCollection [
	| operations blocks start |
	operations := aCollection asArray.
	blocks := OrderedCollection new.
	start := 1.
	[start <= operations size] whileTrue: 
			[| stop |
			stop := self stopOfBlockStartingAt: start in: operations.
			blocks add: (self operations: (operations copyFrom: start to: stop)).
			start := stop + 1].
	^blocks asArray
]

{ #category : 'instance creation' }
GtPdfiDiffBlock class >> operations: anArray [
	^self new setOperations: anArray
]

{ #category : 'instance creation' }
GtPdfiDiffBlock class >> stopOfBlockStartingAt: anIndex in: anArray [
	"INSTRUCTIONS §8.4.2: one depth counter shared by all opener types; an unbalanced block runs to the end"
	| depth |
	depth := 0.
	anIndex to: anArray size
		do: 
			[:index |
			depth := depth + (anArray at: index) operator topLevelDepthChange.
			depth <= 0 ifTrue: [^index]].
	^anArray size
]

{ #category : 'accessing' }
GtPdfiDiffBlock >> area [
	^operations inject: GtPdfiNoArea new
		into: [:area :each | area union: each area]
]

{ #category : 'accessing' }
GtPdfiDiffBlock >> firstIndex [
	^operations first index
]

{ #category : 'accessing' }
GtPdfiDiffBlock >> firstOperatorName [
	^operations first name
]

{ #category : 'accessing' }
GtPdfiDiffBlock >> key [
	^key
]

{ #category : 'accessing' }
GtPdfiDiffBlock >> lastIndex [
	^operations last index
]

{ #category : 'accessing' }
GtPdfiDiffBlock >> operations [
	^operations
]

{ #category : 'printing' }
GtPdfiDiffBlock >> printOn: aStream [
	aStream
		nextPutAll: self rangeDescription;
		nextPutAll: ': ';
		nextPutAll: ((key copyReplaceAll: String lf with: ' ')
					truncateWithElipsisTo: 80)
]

{ #category : 'printing' }
GtPdfiDiffBlock >> rangeDescription [
	^'operations ' , self firstIndex printString , '-'
		, self lastIndex printString
]

{ #category : 'initialization' }
GtPdfiDiffBlock >> setOperations: anArray [
	operations := anArray asArray.
	key := String lf join: (operations collect: [:each | each key])
]
