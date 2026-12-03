"
I am the abstract change of one top-level block between pages A and B of a content diff. I keep the block on each side and the operation changes between them, by default the operations paired one to one as same operations; my subclasses say whether the block is the same, moved, changed, deleted or inserted.
"
Class {
	#name : 'GtPdfiBlockChange',
	#superclass : 'Object',
	#instVars : [
		'blockA',
		'blockB',
		'operationChanges'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiBlockChange class >> from: aBlock to: anotherBlock [
	^self new setBlockA: aBlock blockB: anotherBlock
]

{ #category : 'areas' }
GtPdfiBlockChange >> areaInA [
	^blockA area
]

{ #category : 'areas' }
GtPdfiBlockChange >> areaInB [
	^blockB area
]

{ #category : 'accessing' }
GtPdfiBlockChange >> blockA [
	^blockA
]

{ #category : 'accessing' }
GtPdfiBlockChange >> blockB [
	^blockB
]

{ #category : 'collecting' }
GtPdfiBlockChange >> changedOperations [
	^operationChanges flatCollect: [:each | each changedOperations]
]

{ #category : 'collecting' }
GtPdfiBlockChange >> deletedOperations [
	^operationChanges flatCollect: [:each | each deletedOperations]
]

{ #category : 'collecting' }
GtPdfiBlockChange >> differingOperations [
	^operationChanges flatCollect: [:each | each differingOperations]
]

{ #category : 'views' }
GtPdfiBlockChange >> gtOperationsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		operationChanges: [operationChanges]
		on: aView
		title: 'Operations'
		priority: 20)
		question: 'Which operation changes make up this block change?';
		yourself
]

{ #category : 'views' }
GtPdfiBlockChange >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Change' -> self kindName.
			'Block in A' -> blockA.
			'Block in B' -> blockB.
			'Area in A' -> self areaInA.
			'Area in B' -> self areaInB}]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What kind of block change is this, and which blocks and areas of A and B does it pair?';
		yourself
]

{ #category : 'collecting' }
GtPdfiBlockChange >> insertedOperations [
	^operationChanges flatCollect: [:each | each insertedOperations]
]

{ #category : 'accessing' }
GtPdfiBlockChange >> kindName [
	^self subclassResponsibility
]

{ #category : 'collecting' }
GtPdfiBlockChange >> movedBlocks [
	^#()
]

{ #category : 'accessing' }
GtPdfiBlockChange >> operationChanges [
	^operationChanges
]

{ #category : 'initialization' }
GtPdfiBlockChange >> operationChangesFrom: aBlock to: anotherBlock [
	^aBlock operations with: anotherBlock operations
		collect: [:each :other | GtPdfiSameOperation from: each to: other]
]

{ #category : 'printing' }
GtPdfiBlockChange >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		space;
		nextPutAll: blockA rangeDescription;
		nextPutAll: ' -> ';
		nextPutAll: blockB rangeDescription
]

{ #category : 'initialization' }
GtPdfiBlockChange >> setBlockA: aBlock blockB: anotherBlock [
	blockA := aBlock.
	blockB := anotherBlock.
	operationChanges := (self operationChangesFrom: aBlock to: anotherBlock)
				asArray
]
