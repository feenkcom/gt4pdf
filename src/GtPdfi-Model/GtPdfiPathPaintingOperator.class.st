"
I am a path painting operator: S, s, f, F, f*, B, B*, b, b* or n. I record whether I fill, stroke, use the even-odd rule and close the path; the interpreter applies a pending clip when it paints, and my operations are GtPdfiPathPaintingOperation instances.
"
Class {
	#name : 'GtPdfiPathPaintingOperator',
	#superclass : 'GtPdfiOperator',
	#instVars : [
		'fills',
		'strokes',
		'evenOdd',
		'closes'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPathPaintingOperator class >> familyName [
	^'path painting'
]

{ #category : 'instance creation' }
GtPdfiPathPaintingOperator class >> name: aString description: aDescription fills: aFillsBoolean strokes: aStrokesBoolean evenOdd: anEvenOddBoolean closes: aClosesBoolean [
	^(self name: aString description: aDescription operands: '')
		setFills: aFillsBoolean
		strokes: aStrokesBoolean
		evenOdd: anEvenOddBoolean
		closes: aClosesBoolean
]

{ #category : 'vocabulary' }
GtPdfiPathPaintingOperator class >> operators [
	^
	{self
		name: 'S'
		description: 'stroke the path'
		fills: false
		strokes: true
		evenOdd: false
		closes: false.
	self
		name: 's'
		description: 'close and stroke the path'
		fills: false
		strokes: true
		evenOdd: false
		closes: true.
	self
		name: 'f'
		description: 'fill the path (nonzero winding rule)'
		fills: true
		strokes: false
		evenOdd: false
		closes: false.
	self
		name: 'F'
		description: 'fill the path (nonzero winding rule, obsolete form of f)'
		fills: true
		strokes: false
		evenOdd: false
		closes: false.
	self
		name: 'f*'
		description: 'fill the path (even-odd rule)'
		fills: true
		strokes: false
		evenOdd: true
		closes: false.
	self
		name: 'B'
		description: 'fill (nonzero winding rule) and stroke the path'
		fills: true
		strokes: true
		evenOdd: false
		closes: false.
	self
		name: 'B*'
		description: 'fill (even-odd rule) and stroke the path'
		fills: true
		strokes: true
		evenOdd: true
		closes: false.
	self
		name: 'b'
		description: 'close, fill (nonzero winding rule) and stroke the path'
		fills: true
		strokes: true
		evenOdd: false
		closes: true.
	self
		name: 'b*'
		description: 'close, fill (even-odd rule) and stroke the path'
		fills: true
		strokes: true
		evenOdd: true
		closes: true.
	self
		name: 'n'
		description: 'end the path without painting it'
		fills: false
		strokes: false
		evenOdd: false
		closes: false}
]

{ #category : 'attribution' }
GtPdfiPathPaintingOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk paint: anOperation fills: fills strokes: strokes
]

{ #category : 'accessing' }
GtPdfiPathPaintingOperator >> closes [
	^closes
]

{ #category : 'accessing' }
GtPdfiPathPaintingOperator >> evenOdd [
	^evenOdd
]

{ #category : 'accessing' }
GtPdfiPathPaintingOperator >> fills [
	^fills
]

{ #category : 'interpreting' }
GtPdfiPathPaintingOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter paint: anOperation
]

{ #category : 'operation types' }
GtPdfiPathPaintingOperator >> operationClass [
	^GtPdfiPathPaintingOperation
]

{ #category : 'initialization' }
GtPdfiPathPaintingOperator >> setFills: aFillsBoolean strokes: aStrokesBoolean evenOdd: anEvenOddBoolean closes: aClosesBoolean [
	fills := aFillsBoolean.
	strokes := aStrokesBoolean.
	evenOdd := anEvenOddBoolean.
	closes := aClosesBoolean
]

{ #category : 'accessing' }
GtPdfiPathPaintingOperator >> strokes [
	^strokes
]

{ #category : 'views' }
GtPdfiPathPaintingOperator >> summaryItems [
	^super summaryItems , 
			{'Fills' -> fills.
			'Strokes' -> strokes.
			'Even-odd' -> evenOdd.
			'Closes' -> closes}
]
