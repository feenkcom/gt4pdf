"
I am the ET operator, which ends the text object opened by BT and closes its block. The interpreter applies the clip of text shown with a clipping render mode (Tr 4 to 7), and the GtPdfiExpectedUnitWalk ends its current text run.
"
Class {
	#name : 'GtPdfiEndTextOperator',
	#superclass : 'GtPdfiTextObjectOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiEndTextOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk endText
]

{ #category : 'interpreting' }
GtPdfiEndTextOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter endText: anOperation
]
