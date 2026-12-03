"
I am the abstract role an operator plays in the block structure of a content stream. Subclasses decide how an operation is added to a GtPdfiBlockBuilder (as a plain node, opening a block or closing one) and the depth change (1, 0 or -1) that the diff uses to find top-level blocks; the BX and EX operators override that depth change with 0.
"
Class {
	#name : 'GtPdfiBlockRole',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'building' }
GtPdfiBlockRole >> addOperation: anOperation to: aBlockBuilder [
	^self subclassResponsibility
]

{ #category : 'diff' }
GtPdfiBlockRole >> topLevelDepthChange [
	^self subclassResponsibility
]
