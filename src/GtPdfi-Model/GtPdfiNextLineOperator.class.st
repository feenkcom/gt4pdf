"
I am the T* operator, which moves to the start of the next line by the leading.
"
Class {
	#name : 'GtPdfiNextLineOperator',
	#superclass : 'GtPdfiTextPositioningOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiNextLineOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter nextLine: anOperation
]
