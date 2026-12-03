"
I am the line join field of the graphics state, set by j and by the /LJ entry of an ExtGState, and used by stroking operations.
"
Class {
	#name : 'GtPdfiLineJoinField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiLineJoinField >> extGStateKey [
	^'LJ'
]

{ #category : 'accessing' }
GtPdfiLineJoinField >> name [
	^'line join'
]

{ #category : 'accessing' }
GtPdfiLineJoinField >> valueIn: aGraphicsState [
	^aGraphicsState lineJoin
]
