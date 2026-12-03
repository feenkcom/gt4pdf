"
I am the J operator, which sets the line cap style: 0 butt, 1 round, 2 projecting square. I set the GtPdfiLineCapField.
"
Class {
	#name : 'GtPdfiLineCapOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiLineCapOperator >> fieldsSet [
	^Array with: GtPdfiLineCapField new
]

{ #category : 'interpreting' }
GtPdfiLineCapOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setLineCap: anOperation
]

{ #category : 'accessing' }
GtPdfiLineCapOperator >> operandMeanings [
	^#('line ends: 0 butt, 1 round, 2 projecting square')
]
