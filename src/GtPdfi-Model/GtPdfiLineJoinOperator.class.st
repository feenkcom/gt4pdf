"
I am the j operator, which sets the line join style: 0 miter, 1 round, 2 bevel. I set the GtPdfiLineJoinField.
"
Class {
	#name : 'GtPdfiLineJoinOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiLineJoinOperator >> fieldsSet [
	^Array with: GtPdfiLineJoinField new
]

{ #category : 'interpreting' }
GtPdfiLineJoinOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setLineJoin: anOperation
]

{ #category : 'accessing' }
GtPdfiLineJoinOperator >> operandMeanings [
	^#('line corners: 0 miter, 1 round, 2 bevel')
]
