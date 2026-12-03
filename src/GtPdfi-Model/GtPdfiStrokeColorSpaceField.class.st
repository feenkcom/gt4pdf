"
I am the stroke colour space field of the graphics state, set by the stroking colour operators and used by stroking and text showing operations.
"
Class {
	#name : 'GtPdfiStrokeColorSpaceField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiStrokeColorSpaceField >> name [
	^'stroke colour space'
]

{ #category : 'accessing' }
GtPdfiStrokeColorSpaceField >> valueIn: aGraphicsState [
	^aGraphicsState strokeColorSpace
]
