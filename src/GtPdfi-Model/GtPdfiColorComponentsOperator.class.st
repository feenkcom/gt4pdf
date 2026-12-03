"
I am a colour operator that sets the stroking or nonstroking colour from my operands: SC, SCN, sc or scn. MuPDF reports SC as SCN and sc as scn.
"
Class {
	#name : 'GtPdfiColorComponentsOperator',
	#superclass : 'GtPdfiColorOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiColorComponentsOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setColor: anOperation
]
