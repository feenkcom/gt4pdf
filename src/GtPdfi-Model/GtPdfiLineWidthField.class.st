"
I am the line width field of the graphics state, set by w and by the /LW entry of an ExtGState, and used by stroking operations.
"
Class {
	#name : 'GtPdfiLineWidthField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiLineWidthField >> extGStateKey [
	^'LW'
]

{ #category : 'accessing' }
GtPdfiLineWidthField >> name [
	^'line width'
]

{ #category : 'accessing' }
GtPdfiLineWidthField >> valueIn: aGraphicsState [
	^aGraphicsState lineWidth
]
