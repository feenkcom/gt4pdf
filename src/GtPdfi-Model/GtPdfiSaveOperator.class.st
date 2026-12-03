"
I am the q operator, which saves the graphics state and opens a GtPdfiSaveBlock. The interpreter pushes the current state and the GtPdfiExpectedUnitWalk starts counting clips for the new level; my operations are GtPdfiBlockDelimiterOperation instances.
"
Class {
	#name : 'GtPdfiSaveOperator',
	#superclass : 'GtPdfiSpecialGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiSaveOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk save
]

{ #category : 'interpreting' }
GtPdfiSaveOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter save: anOperation
]

{ #category : 'operation types' }
GtPdfiSaveOperator >> operationClass [
	^GtPdfiBlockDelimiterOperation
]
