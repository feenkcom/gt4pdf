"
I am the path geometry of the m, l, c, v and y operators: the operands read as consecutive x y pairs.
"
Class {
	#name : 'GtPdfiPointsGeometry',
	#superclass : 'GtPdfiPathGeometry',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'geometry' }
GtPdfiPointsGeometry >> pointsOf: anOperation [
	| numbers |
	numbers := anOperation numbers.
	^(1 to: numbers size - 1 by: 2)
		collect: [:each | (numbers at: each) @ (numbers at: each + 1)]
]
