"
I am the TL operator, which sets the text leading: the distance between baselines used by T* and the quote operators, in unscaled text space. I set the GtPdfiLeadingField.
"
Class {
	#name : 'GtPdfiLeadingOperator',
	#superclass : 'GtPdfiTextStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiLeadingOperator >> fieldsSet [
	^Array with: GtPdfiLeadingField new
]

{ #category : 'interpreting' }
GtPdfiLeadingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setLeading: anOperation
]

{ #category : 'accessing' }
GtPdfiLeadingOperator >> operandMeanings [
	^#('distance between baselines, used by T*, '' and " (unscaled text space)')
]
