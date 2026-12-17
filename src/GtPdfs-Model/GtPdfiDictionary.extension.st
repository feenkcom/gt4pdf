Extension { #name : 'GtPdfiDictionary' }

{ #category : '*GtPdfs-Model' }
GtPdfiDictionary >> pdfsWalk: anObjectWalk type: aString [
	anObjectWalk visitDictionary: self type: aString
]
