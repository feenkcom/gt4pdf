"
I am the path geometry of the re operator: the four corners of the rectangle x y width height, or no points when there are not exactly four numbers.
"
Class {
	#name : 'GtPdfiRectangleGeometry',
	#superclass : 'GtPdfiPathGeometry',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'geometry' }
GtPdfiRectangleGeometry >> pointsOf: anOperation [
	"PDF 32000-1 §8.5.2.1: re x y width height appends the rectangle as a closed subpath of its four corners"
	| numbers right top |
	numbers := anOperation numbers.
	numbers size = 4 ifFalse: [^#()].
	right := numbers first + numbers third.
	top := numbers second + numbers fourth.
	^Array
		with: numbers first @ numbers second
		with: right @ numbers second
		with: right @ top
		with: numbers first @ top
]
