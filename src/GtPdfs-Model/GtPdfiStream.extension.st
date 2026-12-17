Extension { #name : 'GtPdfiStream' }

{ #category : '*GtPdfs-Model' }
GtPdfiStream >> pdfsWalk: anObjectWalk type: aString [
	anObjectWalk visitStream: self type: aString
]
