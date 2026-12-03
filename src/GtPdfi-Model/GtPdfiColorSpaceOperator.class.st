"
I am the CS or cs operator, which sets the stroking or nonstroking colour space named by my operand. The interpreter also resets the colour of that side to the initial colour of the space.
"
Class {
	#name : 'GtPdfiColorSpaceOperator',
	#superclass : 'GtPdfiColorOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiColorSpaceOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setColorSpace: anOperation
]
