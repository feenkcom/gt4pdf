"
I am the block role of an operator that closes a block (Q, ET, EMC, EX). I hold the names of the operators that may open that block: the builder closes the innermost open block of the tree only when its opener has one of these names, otherwise the operation stays a plain operation in the tree; it is unbalanced only when no block of its kind is open. My top-level depth change is -1, except that the EX operator answers 0 itself.
"
Class {
	#name : 'GtPdfiClosesBlock',
	#superclass : 'GtPdfiBlockRole',
	#instVars : [
		'openerNames'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiClosesBlock class >> openerNames: anArray [
	^self new setOpenerNames: anArray
]

{ #category : 'building' }
GtPdfiClosesBlock >> addOperation: anOperation to: aBlockBuilder [
	aBlockBuilder close: anOperation openedBy: openerNames
]

{ #category : 'printing' }
GtPdfiClosesBlock >> printOn: aStream [
	aStream nextPutAll: 'closes a block opened by '.
	openerNames do: [:each | aStream nextPutAll: each]
		separatedBy: [aStream nextPutAll: ' or ']
]

{ #category : 'initialization' }
GtPdfiClosesBlock >> setOpenerNames: anArray [
	openerNames := anArray
]

{ #category : 'diff' }
GtPdfiClosesBlock >> topLevelDepthChange [
	^-1
]
