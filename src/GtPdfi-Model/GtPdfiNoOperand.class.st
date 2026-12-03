"
I am the missing operand of a GtPdfiOperandDifference when one operation has fewer operands than the other. My key is none, I am not a number, and numberOr: answers its default.
"
Class {
	#name : 'GtPdfiNoOperand',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'testing' }
GtPdfiNoOperand >> isNumber [
	^false
]

{ #category : 'accessing' }
GtPdfiNoOperand >> key [
	^'none'
]

{ #category : 'accessing' }
GtPdfiNoOperand >> numberOr: aDefault [
	^aDefault
]

{ #category : 'printing' }
GtPdfiNoOperand >> printOn: aStream [
	aStream nextPutAll: 'none'
]
