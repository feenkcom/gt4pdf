"
I am the Q operator, which restores the graphics state saved by the matching q and closes its block. The interpreter restores the saved state, and the GtPdfiExpectedUnitWalk expects a popClip for each clip set since that q; my operations are GtPdfiBlockDelimiterOperation instances.
"
Class {
	#name : 'GtPdfiRestoreOperator',
	#superclass : 'GtPdfiSpecialGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiRestoreOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk restore: anOperation
]

{ #category : 'interpreting' }
GtPdfiRestoreOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter restore: anOperation
]

{ #category : 'operation types' }
GtPdfiRestoreOperator >> operationClass [
	^GtPdfiBlockDelimiterOperation
]
