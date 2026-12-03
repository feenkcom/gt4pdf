"
I am a block of page B with no counterpart in page A. My A side is a GtPdfiNoDiffBlock and every one of my operations is a GtPdfiInsertedOperation.
"
Class {
	#name : 'GtPdfiInsertedBlock',
	#superclass : 'GtPdfiBlockChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInsertedBlock class >> block: aBlock [
	^self from: GtPdfiNoDiffBlock new to: aBlock
]

{ #category : 'accessing' }
GtPdfiInsertedBlock >> kindName [
	^'inserted'
]

{ #category : 'initialization' }
GtPdfiInsertedBlock >> operationChangesFrom: aBlock to: anotherBlock [
	^anotherBlock operations
		collect: [:each | GtPdfiInsertedOperation operation: each]
]
