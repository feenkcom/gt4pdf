"
I am an operator whose token is not in the vocabulary; the tokenizer creates me by name for such a token. I have no effect and no operand names, MuPDF reports no name for me, and my operations are plain GtPdfiOperation instances.
"
Class {
	#name : 'GtPdfiUnknownOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiUnknownOperator class >> familyName [
	^'unknown'
]

{ #category : 'instance creation' }
GtPdfiUnknownOperator class >> named: aString [
	^self
		name: aString
		description: 'an operator that is not in the PDF vocabulary; it has no effect'
		operands: ''
		blockRole: GtPdfiNoBlockRole new
		reportedNames: #()
]

{ #category : 'vocabulary' }
GtPdfiUnknownOperator class >> operators [
	^#()
]

{ #category : 'operation types' }
GtPdfiUnknownOperator >> operationClass [
	^GtPdfiOperation
]
