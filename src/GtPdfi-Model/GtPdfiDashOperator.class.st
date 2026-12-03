"
I am the d operator, which sets the dash pattern: the lengths of the dashes and gaps, and where in the pattern the line starts. I set the GtPdfiDashField.
"
Class {
	#name : 'GtPdfiDashOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiDashOperator >> fieldsSet [
	^Array with: GtPdfiDashField new
]

{ #category : 'interpreting' }
GtPdfiDashOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setDash: anOperation
]

{ #category : 'accessing' }
GtPdfiDashOperator >> operandMeanings [
	^#('lengths of the dashes and gaps (empty: a solid line)' 'where in the pattern the line starts')
]
