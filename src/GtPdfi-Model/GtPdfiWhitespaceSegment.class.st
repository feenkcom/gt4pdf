"
I am a run of whitespace and comments between the constructs of a file, excluding %%EOF markers.
"
Class {
	#name : 'GtPdfiWhitespaceSegment',
	#superclass : 'GtPdfiSegment',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiWhitespaceSegment >> kindName [
	^'whitespace'
]

{ #category : 'accessing' }
GtPdfiWhitespaceSegment >> label [
	^'ws'
]
