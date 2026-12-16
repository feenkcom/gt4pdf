"
I am a warning finding that the data of a stream could not be decoded, or were decoded around a problem, either by a filter of the scanner (the description names the filter and the problem) or by the backend.
"
Class {
	#name : 'GtPdfiStreamDecodeFailedFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiStreamDecodeFailedFinding >> severity [
	^GtPdfiWarning new
]
