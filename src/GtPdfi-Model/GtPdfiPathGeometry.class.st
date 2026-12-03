"
I am the abstract geometry of a path construction operator. Subclasses answer the points an operation adds, read from its operands; the rows of the operation's geometry view are built from those points.
"
Class {
	#name : 'GtPdfiPathGeometry',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'geometry' }
GtPdfiPathGeometry >> pointsOf: anOperation [
	^self subclassResponsibility
]

{ #category : 'views' }
GtPdfiPathGeometry >> rowsOf: anOperation [
	^anOperation rowsOfPoints: (self pointsOf: anOperation)
]
