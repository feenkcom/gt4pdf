"
I am an operation of a text state operator, such as Tc, Tw, Tz, TL, Tr or Ts. The fields I set are those my operator answers, and a diff categorises my changes as text style.
"
Class {
	#name : 'GtPdfiTextStateOperation',
	#superclass : 'GtPdfiStateOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiTextStateOperation >> categoryNoun [
	^'text style'
]

{ #category : 'effects' }
GtPdfiTextStateOperation >> fieldsSet [
	^operator fieldsSet
]
