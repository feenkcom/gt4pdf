"
I am the family of text state operators: Tc, Tw, Tz, TL, Tf, Tr and Ts. Each operator is an instance of one of my subclasses, which answers the state fields it sets and how the interpreter applies it. Their operations are GtPdfiTextStateOperation instances, GtPdfiFontOperation for Tf.
"
Class {
	#name : 'GtPdfiTextStateOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiTextStateOperator class >> familyName [
	^'text state'
]

{ #category : 'vocabulary' }
GtPdfiTextStateOperator class >> operators [
	^
	{GtPdfiCharacterSpacingOperator
		name: 'Tc'
		description: 'set the character spacing'
		operands: 'spacing'.
	GtPdfiWordSpacingOperator
		name: 'Tw'
		description: 'set the word spacing'
		operands: 'spacing'.
	GtPdfiHorizontalScalingOperator
		name: 'Tz'
		description: 'set the horizontal scaling (percent)'
		operands: 'scale'.
	GtPdfiLeadingOperator
		name: 'TL'
		description: 'set the text leading'
		operands: 'leading'.
	GtPdfiFontOperator
		name: 'Tf'
		description: 'select a font of the resources and its size'
		operands: 'font size'.
	GtPdfiRenderModeOperator
		name: 'Tr'
		description: 'set the text rendering mode'
		operands: 'mode'.
	GtPdfiRiseOperator
		name: 'Ts'
		description: 'set the text rise'
		operands: 'rise'}
]

{ #category : 'operation types' }
GtPdfiTextStateOperator >> fieldsSet [
	^self subclassResponsibility
]

{ #category : 'operation types' }
GtPdfiTextStateOperator >> operationClass [
	^GtPdfiTextStateOperation
]
