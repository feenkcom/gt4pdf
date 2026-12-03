"
I am a block of page A with no counterpart in page B. My B side is a GtPdfiNoDiffBlock and every one of my operations is a GtPdfiDeletedOperation.
"
Class {
	#name : 'GtPdfiDeletedBlock',
	#superclass : 'GtPdfiBlockChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDeletedBlock class >> block: aBlock [
	^self from: aBlock to: GtPdfiNoDiffBlock new
]

{ #category : 'accessing' }
GtPdfiDeletedBlock >> kindName [
	^'deleted'
]

{ #category : 'initialization' }
GtPdfiDeletedBlock >> operationChangesFrom: aBlock to: anotherBlock [
	^aBlock operations
		collect: [:each | GtPdfiDeletedOperation operation: each]
]
