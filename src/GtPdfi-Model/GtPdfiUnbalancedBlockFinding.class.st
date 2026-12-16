"
I am a warning finding, added once per content source by GtPdfiBlockBuilder, about block operations that do not balance within their own kind (q/Q, BT/ET, BMC or BDC/EMC, BX/EX): closers with no open block of their kind, a BT inside an open BT (text objects do not nest), and blocks of a kind still open at the end. Kinds may interleave. The description gives their count and the first three.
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
