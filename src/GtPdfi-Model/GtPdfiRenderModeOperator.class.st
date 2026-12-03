"
I am the Tr operator, which sets the text rendering mode: 0 fill, 1 stroke, 2 fill and stroke, 3 invisible, 4 to 7 the same and add to the clip. I set the GtPdfiRenderModeField.
"
Class {
	#name : 'GtPdfiRenderModeOperator',
	#superclass : 'GtPdfiTextStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiRenderModeOperator >> fieldsSet [
	^Array with: GtPdfiRenderModeField new
]

{ #category : 'interpreting' }
GtPdfiRenderModeOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setRenderMode: anOperation
]

{ #category : 'accessing' }
GtPdfiRenderModeOperator >> operandMeanings [
	^#('0 fill, 1 stroke, 2 fill and stroke, 3 invisible; 4 to 7 the same and add to the clip')
]
