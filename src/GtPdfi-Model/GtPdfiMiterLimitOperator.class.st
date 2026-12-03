"
I am the M operator, which sets the miter limit: the longest miter allowed, as a ratio to the line width. I set the GtPdfiMiterLimitField.
"
Class {
	#name : 'GtPdfiMiterLimitOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiMiterLimitOperator >> fieldsSet [
	^Array with: GtPdfiMiterLimitField new
]

{ #category : 'interpreting' }
GtPdfiMiterLimitOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setMiterLimit: anOperation
]

{ #category : 'accessing' }
GtPdfiMiterLimitOperator >> operandMeanings [
	^#('longest miter allowed, as a ratio to the line width')
]
