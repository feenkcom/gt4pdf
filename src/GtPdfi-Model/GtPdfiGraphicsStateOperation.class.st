"
I am an operation of a general graphics state operator, such as w, J or d. The fields I set are those my operator answers, and a diff categorises my changes as graphics state.
"
Class {
	#name : 'GtPdfiGraphicsStateOperation',
	#superclass : 'GtPdfiStateOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiGraphicsStateOperation >> categoryNoun [
	^'graphics state'
]

{ #category : 'effects' }
GtPdfiGraphicsStateOperation >> fieldsSet [
	^operator fieldsSet
]
