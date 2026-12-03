"
I am the i operator, which sets the flatness tolerance for drawing curves as line segments, in device pixels. I set the GtPdfiFlatnessField.
"
Class {
	#name : 'GtPdfiFlatnessOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiFlatnessOperator >> fieldsSet [
	^Array with: GtPdfiFlatnessField new
]

{ #category : 'interpreting' }
GtPdfiFlatnessOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setFlatness: anOperation
]

{ #category : 'accessing' }
GtPdfiFlatnessOperator >> operandMeanings [
	^#('tolerance for drawing curves as line segments, in device pixels')
]
