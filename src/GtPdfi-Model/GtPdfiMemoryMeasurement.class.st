"
I am a memory report that counts every object GtPdfiMemoryWalk reaches from my subject, a document, a page or a document diff, unlike GtPdfiMemoryEstimate, which scales sampled pages.
"
Class {
	#name : 'GtPdfiMemoryMeasurement',
	#superclass : 'GtPdfiMemoryReport',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMemoryMeasurement >> kindName [
	^'measurement'
]
