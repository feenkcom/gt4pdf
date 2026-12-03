"
I am the TD operator, which moves like Td to the start of the next line and also sets the leading to -ty.
"
Class {
	#name : 'GtPdfiMoveTextSettingLeadingOperator',
	#superclass : 'GtPdfiTextPositioningOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiMoveTextSettingLeadingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter moveTextSettingLeading: anOperation
]

{ #category : 'accessing' }
GtPdfiMoveTextSettingLeadingOperator >> operandMeanings [
	^#('horizontal offset from the start of the current line (text space)' 'vertical offset from the start of the current line (text space, upwards); the leading becomes -ty')
]
