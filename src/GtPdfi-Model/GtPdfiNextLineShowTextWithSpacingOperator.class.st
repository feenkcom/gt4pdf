"
I am the double-quote operator, which sets the word and character spacing, moves to the next line and shows a string. With other than three operands the interpreter treats me as the single-quote operator; MuPDF never reports me.
"
Class {
	#name : 'GtPdfiNextLineShowTextWithSpacingOperator',
	#superclass : 'GtPdfiTextShowingOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiNextLineShowTextWithSpacingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter nextLineShowTextWithSpacing: anOperation
]
