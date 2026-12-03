"
I am the Ts operator, which sets the text rise: the distance of the baseline above its normal position, positive for a superscript. I set the GtPdfiRiseField.
"
Class {
	#name : 'GtPdfiRiseOperator',
	#superclass : 'GtPdfiTextStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiRiseOperator >> fieldsSet [
	^Array with: GtPdfiRiseField new
]

{ #category : 'interpreting' }
GtPdfiRiseOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setRise: anOperation
]

{ #category : 'accessing' }
GtPdfiRiseOperator >> operandMeanings [
	^#('distance of the baseline above its normal position (positive for a superscript)')
]
