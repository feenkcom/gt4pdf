"
I am the %%EOF marker of a file. The scanner closes the current revision at me, except at the first marker of a linearized file.
"
Class {
	#name : 'GtPdfiEofSegment',
	#superclass : 'GtPdfiSegment',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'testing' }
GtPdfiEofSegment >> isEof [
	^true
]

{ #category : 'accessing' }
GtPdfiEofSegment >> kindName [
	^'eof'
]
