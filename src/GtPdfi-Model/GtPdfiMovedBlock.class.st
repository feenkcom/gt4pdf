"
I am a block of page A that the Myers match of the block keys leaves unmatched but that has the same key as an unmatched block of page B. My operations are paired as same operations, so none of them differs, but I count as a moved and differing block.
"
Class {
	#name : 'GtPdfiMovedBlock',
	#superclass : 'GtPdfiBlockChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMovedBlock >> kindName [
	^'moved'
]

{ #category : 'collecting' }
GtPdfiMovedBlock >> movedBlocks [
	^{self}
]
