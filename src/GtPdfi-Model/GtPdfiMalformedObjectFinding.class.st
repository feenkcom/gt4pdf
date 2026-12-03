"
I am a warning finding, added by GtPdfiScanner, that an indirect object in the file or in an object stream could not be parsed, does not end with endobj, or has a stream without endstream.
"
Class {
	#name : 'GtPdfiMalformedObjectFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMalformedObjectFinding >> severity [
	^GtPdfiWarning new
]
