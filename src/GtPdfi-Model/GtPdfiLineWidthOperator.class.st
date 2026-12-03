"
I am the w operator, which sets the line width in user space. I set the GtPdfiLineWidthField.
"
Class {
	#name : 'GtPdfiLineWidthOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiLineWidthOperator >> fieldsSet [
	^Array with: GtPdfiLineWidthField new
]

{ #category : 'interpreting' }
GtPdfiLineWidthOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setLineWidth: anOperation
]

{ #category : 'accessing' }
GtPdfiLineWidthOperator >> operandMeanings [
	^#('line width (user space)')
]
