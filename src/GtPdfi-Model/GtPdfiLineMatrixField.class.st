"
I am the text line matrix field of the graphics state, set by the text positioning operators and used by text showing operations.
"
Class {
	#name : 'GtPdfiLineMatrixField',
	#superclass : 'GtPdfiStateField',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiLineMatrixField >> name [
	^'line matrix'
]

{ #category : 'accessing' }
GtPdfiLineMatrixField >> valueIn: aGraphicsState [
	^aGraphicsState lineMatrix
]
