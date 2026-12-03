"
I am a warning finding, added by GtPdfiDump, that the scan and the backend disagree about an object: it exists in only one of them, or it is a stream in only one of them.
"
Class {
	#name : 'GtPdfiObjectMismatchFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiObjectMismatchFinding >> severity [
	^GtPdfiWarning new
]
