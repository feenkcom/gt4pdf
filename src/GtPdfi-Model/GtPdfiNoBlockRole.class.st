"
I am the block role of an operator that neither opens nor closes a block: its operation is added as a plain node of the current block, and I do not change the top-level depth.
"
Class {
	#name : 'GtPdfiNoBlockRole',
	#superclass : 'GtPdfiBlockRole',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'building' }
GtPdfiNoBlockRole >> addOperation: anOperation to: aBlockBuilder [
	aBlockBuilder add: anOperation
]

{ #category : 'printing' }
GtPdfiNoBlockRole >> printOn: aStream [
	aStream nextPutAll: 'none'
]

{ #category : 'diff' }
GtPdfiNoBlockRole >> topLevelDepthChange [
	^0
]
