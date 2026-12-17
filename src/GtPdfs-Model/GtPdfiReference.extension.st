Extension { #name : 'GtPdfiReference' }

{ #category : '*GtPdfs-Model' }
GtPdfiReference >> pdfsWalk: anObjectWalk type: aString [
	anObjectWalk visitReference: self type: aString
]
