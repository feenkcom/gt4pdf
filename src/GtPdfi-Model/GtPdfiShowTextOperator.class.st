"
I am the Tj or TJ operator: Tj shows a string, TJ an array of strings with individual glyph positioning. The interpreter shows each of my operands.
"
Class {
	#name : 'GtPdfiShowTextOperator',
	#superclass : 'GtPdfiTextShowingOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiShowTextOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter showText: anOperation
]
