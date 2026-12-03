"
I am the path geometry of the h operator: it adds no points, and its geometry view shows a single row saying that it closes the current subpath.
"
Class {
	#name : 'GtPdfiClosePathGeometry',
	#superclass : 'GtPdfiPathGeometry',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'geometry' }
GtPdfiClosePathGeometry >> pointsOf: anOperation [
	^#()
]

{ #category : 'views' }
GtPdfiClosePathGeometry >> rowsOf: anOperation [
	^Array with: (Array with: 'closes the current subpath' with: '' with: '')
]
