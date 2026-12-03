"
I am an operation of the cm operator. I set the CTM field, and my Transform view shows my matrix with its translation, scales and rotation, and the CTM before and after.
"
Class {
	#name : 'GtPdfiTransformOperation',
	#superclass : 'GtPdfiStateOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiTransformOperation >> categoryNoun [
	^'transform'
]

{ #category : 'effects' }
GtPdfiTransformOperation >> fieldsSet [
	^Array with: GtPdfiCtmField new
]

{ #category : 'views' }
GtPdfiTransformOperation >> gtTransformFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[| matrix |
			matrix := self matrix.

			{'Matrix' -> matrix.
			'Translation' -> (GtPdfiViewSupport pointText: matrix translation).
			'Scale x' -> (GtPdfiValue keyOfNumber: matrix scaleX).
			'Scale y' -> (GtPdfiValue keyOfNumber: matrix scaleY).
			'Rotation (degrees)' -> (GtPdfiValue keyOfNumber: matrix rotationDegrees).
			'CTM before' -> self stateBefore ctm.
			'CTM after' -> self stateAfter ctm}]
		on: aView
		title: 'Transform'
		priority: 3)
		question: 'How does this operation translate, scale and rotate the current transformation matrix?';
		yourself
]
