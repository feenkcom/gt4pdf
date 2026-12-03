"
I am the line cap field of the graphics state, set by J and by the /LC entry of an ExtGState, and used by stroking operations.
"
Class {
	#name : 'GtPdfiLineCapField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiLineCapField >> extGStateKey [
	^'LC'
]

{ #category : 'accessing' }
GtPdfiLineCapField >> name [
	^'line cap'
]

{ #category : 'accessing' }
GtPdfiLineCapField >> valueIn: aGraphicsState [
	^aGraphicsState lineCap
]
