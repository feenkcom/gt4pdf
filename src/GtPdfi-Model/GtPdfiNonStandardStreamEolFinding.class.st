"
I am a warning finding, added by GtPdfiScanner, that the stream keyword of an object is followed by CR alone or by no end-of-line instead of CRLF or LF.
"
Class {
	#name : 'GtPdfiNonStandardStreamEolFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNonStandardStreamEolFinding >> severity [
	^GtPdfiWarning new
]
