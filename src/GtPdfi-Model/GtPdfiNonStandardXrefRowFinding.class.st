"
I am a warning finding, added by GtPdfiScanner, that the rows of an xref table are not all 20 bytes long.
"
Class {
	#name : 'GtPdfiNonStandardXrefRowFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNonStandardXrefRowFinding >> severity [
	^GtPdfiWarning new
]
