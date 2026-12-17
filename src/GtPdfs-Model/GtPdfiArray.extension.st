Extension { #name : 'GtPdfiArray' }

{ #category : '*GtPdfs-Model' }
GtPdfiArray >> pdfsWalk: anObjectWalk type: aString [
	anObjectWalk visitArray: self type: aString
]
