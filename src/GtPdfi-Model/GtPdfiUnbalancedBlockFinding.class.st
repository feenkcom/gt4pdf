"
I am a warning finding, added once per content source by GtPdfiBlockBuilder, about unbalanced block operations: closers that do not match the innermost open block, and blocks still open at the end. The description gives their count and the first three.
"
Class {
	#name : 'GtPdfiUnbalancedBlockFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiUnbalancedBlockFinding >> severity [
	^GtPdfiWarning new
]
