"
I am a warning finding, added by GtPdfiDump, that the backend reported it repaired the document while reading it.
"
Class {
	#name : 'GtPdfiBackendRepairedFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiBackendRepairedFinding >> severity [
	^GtPdfiWarning new
]
