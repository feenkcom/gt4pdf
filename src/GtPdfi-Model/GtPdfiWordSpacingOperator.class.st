"
I am the Tw operator, which sets the word spacing: extra space after every single-byte space code 32, in unscaled text space. I set the GtPdfiWordSpacingField.
"
Class {
	#name : 'GtPdfiWordSpacingOperator',
	#superclass : 'GtPdfiTextStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiWordSpacingOperator >> fieldsSet [
	^Array with: GtPdfiWordSpacingField new
]

{ #category : 'interpreting' }
GtPdfiWordSpacingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setWordSpacing: anOperation
]

{ #category : 'accessing' }
GtPdfiWordSpacingOperator >> operandMeanings [
	^#('extra space after every single-byte space code 32 (unscaled text space)')
]
