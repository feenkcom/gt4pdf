"
I am the current transformation matrix (CTM) field of the graphics state, set by cm and used by every drawing operation.
"
Class {
	#name : 'GtPdfiCtmField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiCtmField >> name [
	^'CTM'
]

{ #category : 'accessing' }
GtPdfiCtmField >> valueIn: aGraphicsState [
	^aGraphicsState ctm
]
