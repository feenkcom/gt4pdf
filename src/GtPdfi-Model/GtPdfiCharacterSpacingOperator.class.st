"
I am the Tc operator, which sets the character spacing: extra space after every glyph, in unscaled text space. I set the GtPdfiCharacterSpacingField.
"
Class {
	#name : 'GtPdfiCharacterSpacingOperator',
	#superclass : 'GtPdfiTextStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiCharacterSpacingOperator >> fieldsSet [
	^Array with: GtPdfiCharacterSpacingField new
]

{ #category : 'interpreting' }
GtPdfiCharacterSpacingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setCharacterSpacing: anOperation
]

{ #category : 'accessing' }
GtPdfiCharacterSpacingOperator >> operandMeanings [
	^#('extra space after every glyph (unscaled text space)')
]
