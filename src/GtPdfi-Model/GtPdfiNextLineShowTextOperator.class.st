"
I am the single-quote operator, which moves to the next line and shows the string of my last operand.
"
Class {
	#name : 'GtPdfiNextLineShowTextOperator',
	#superclass : 'GtPdfiTextShowingOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiNextLineShowTextOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter nextLineShowText: anOperation
]
