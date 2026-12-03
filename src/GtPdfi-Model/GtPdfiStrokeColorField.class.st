"
I am the stroke colour field of the graphics state, set by the stroking colour operators and used by stroking and text showing operations.
"
Class {
	#name : 'GtPdfiStrokeColorField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiStrokeColorField >> name [
	^'stroke colour'
]

{ #category : 'accessing' }
GtPdfiStrokeColorField >> valueIn: aGraphicsState [
	^aGraphicsState strokeColor
]
