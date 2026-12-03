"
I am an info finding, added once per xref section by GtPdfiScanner, listing its in-use entries at offset 0, which mark deleted objects written as in use.
"
Class {
	#name : 'GtPdfiZeroOffsetXrefEntryFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiZeroOffsetXrefEntryFinding >> severity [
	^GtPdfiInfo new
]
