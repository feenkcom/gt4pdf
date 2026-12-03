"
I am one row of the operand comparison of a changed operation: the operands at one position in A and B, with a GtPdfiNoOperand on the side that has fewer. My name and meaning come from the operator when both operations have as many operands as it names, otherwise my name is the position; I differ when the keys differ, and answer B - A when both operands are numbers.
"
Class {
	#name : 'GtPdfiOperandDifference',
	#superclass : 'Object',
	#instVars : [
		'name',
		'meaning',
		'operandA',
		'operandB'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiOperandDifference class >> name: aString meaning: anotherString operandA: aValue operandB: anotherValue [
	^self new
		setName: aString
		meaning: anotherString
		operandA: aValue
		operandB: anotherValue
]

{ #category : 'accessing' }
GtPdfiOperandDifference >> deltaDescription [
	"INSTRUCTIONS §14.5: B - A when both operands are numbers"
	^(operandA isNumber and: [operandB isNumber])
		ifTrue: 
			[GtPdfiValue keyOfNumber: (operandB numberOr: 0) - (operandA numberOr: 0)]
		ifFalse: ['']
]

{ #category : 'views' }
GtPdfiOperandDifference >> emphasized: aString [
	| text |
	text := aString asRopedText.
	self isDifferent ifTrue: [text bold].
	^text
]

{ #category : 'testing' }
GtPdfiOperandDifference >> isDifferent [
	^self keyInA ~= self keyInB
]

{ #category : 'accessing' }
GtPdfiOperandDifference >> keyInA [
	^operandA key
]

{ #category : 'accessing' }
GtPdfiOperandDifference >> keyInB [
	^operandB key
]

{ #category : 'accessing' }
GtPdfiOperandDifference >> meaning [
	^meaning
]

{ #category : 'accessing' }
GtPdfiOperandDifference >> name [
	^name
]

{ #category : 'accessing' }
GtPdfiOperandDifference >> operandA [
	^operandA
]

{ #category : 'accessing' }
GtPdfiOperandDifference >> operandB [
	^operandB
]

{ #category : 'printing' }
GtPdfiOperandDifference >> printOn: aStream [
	aStream
		nextPutAll: name;
		space;
		nextPutAll: self keyInA;
		nextPutAll: ' -> ';
		nextPutAll: self keyInB
]

{ #category : 'initialization' }
GtPdfiOperandDifference >> setName: aString meaning: anotherString operandA: aValue operandB: anotherValue [
	name := aString.
	meaning := anotherString.
	operandA := aValue.
	operandB := anotherValue
]
