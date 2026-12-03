"
I am a warning finding, added by GtPdfiScanner, that no %%EOF marker closes a revision of the file, so the whole file was closed as one revision.
"
Class {
	#name : 'GtPdfiMissingEofFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMissingEofFinding >> severity [
	^GtPdfiWarning new
]
