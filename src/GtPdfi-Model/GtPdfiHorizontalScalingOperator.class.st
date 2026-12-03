"
I am the Tz operator, which sets the horizontal scaling of the glyphs, in percent (100 = none). I set the GtPdfiHorizontalScalingField.
"
Class {
	#name : 'GtPdfiHorizontalScalingOperator',
	#superclass : 'GtPdfiTextStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiHorizontalScalingOperator >> fieldsSet [
	^Array with: GtPdfiHorizontalScalingField new
]

{ #category : 'interpreting' }
GtPdfiHorizontalScalingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setHorizontalScaling: anOperation
]

{ #category : 'accessing' }
GtPdfiHorizontalScalingOperator >> operandMeanings [
	^#('horizontal scaling of the glyphs, in percent (100 = none)')
]
