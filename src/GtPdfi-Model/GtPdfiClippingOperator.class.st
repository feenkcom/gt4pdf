"
I am a clipping operator: W or W*, which differ only in using the even-odd rule. The interpreter and the GtPdfiExpectedUnitWalk mark a pending clip that the next path painting operator applies; my operations are GtPdfiClippingOperation instances.
"
Class {
	#name : 'GtPdfiClippingOperator',
	#superclass : 'GtPdfiOperator',
	#instVars : [
		'evenOdd'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiClippingOperator class >> familyName [
	^'clipping'
]

{ #category : 'instance creation' }
GtPdfiClippingOperator class >> name: aString description: aDescription evenOdd: aBoolean [
	^(self name: aString description: aDescription operands: '')
		setEvenOdd: aBoolean
]

{ #category : 'vocabulary' }
GtPdfiClippingOperator class >> operators [
	^
	{self
		name: 'W'
		description: 'intersect the clipping path with the current path (nonzero winding rule) when it is painted'
		evenOdd: false.
	self
		name: 'W*'
		description: 'intersect the clipping path with the current path (even-odd rule) when it is painted'
		evenOdd: true}
]

{ #category : 'attribution' }
GtPdfiClippingOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk markClip
]

{ #category : 'accessing' }
GtPdfiClippingOperator >> evenOdd [
	^evenOdd
]

{ #category : 'interpreting' }
GtPdfiClippingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter markClip: anOperation
]

{ #category : 'operation types' }
GtPdfiClippingOperator >> operationClass [
	^GtPdfiClippingOperation
]

{ #category : 'initialization' }
GtPdfiClippingOperator >> setEvenOdd: aBoolean [
	evenOdd := aBoolean
]

{ #category : 'views' }
GtPdfiClippingOperator >> summaryItems [
	^super summaryItems , {'Even-odd' -> evenOdd}
]
