"
I am the BT operator, which begins a text object and opens a GtPdfiTextBlock. The interpreter resets the text matrix and the text line matrix to the identity.
"
Class {
	#name : 'GtPdfiBeginTextOperator',
	#superclass : 'GtPdfiTextObjectOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'interpreting' }
GtPdfiBeginTextOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter beginText: anOperation
]
