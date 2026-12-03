"
I am the block role of an operator that opens a block (q, BT, BMC, BDC, BX). I create an instance of my block class with the operation as its opener and open it in the block builder. My top-level depth change is 1, except that the BX operator answers 0 itself.
"
Class {
	#name : 'GtPdfiOpensBlock',
	#superclass : 'GtPdfiBlockRole',
	#instVars : [
		'blockClass'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiOpensBlock class >> blockClass: aClass [
	^self new setBlockClass: aClass
]

{ #category : 'building' }
GtPdfiOpensBlock >> addOperation: anOperation to: aBlockBuilder [
	aBlockBuilder
		open: (blockClass source: anOperation source opener: anOperation)
]

{ #category : 'printing' }
GtPdfiOpensBlock >> printOn: aStream [
	aStream
		nextPutAll: 'opens a ';
		nextPutAll: blockClass name
]

{ #category : 'initialization' }
GtPdfiOpensBlock >> setBlockClass: aClass [
	blockClass := aClass
]

{ #category : 'diff' }
GtPdfiOpensBlock >> topLevelDepthChange [
	^1
]
