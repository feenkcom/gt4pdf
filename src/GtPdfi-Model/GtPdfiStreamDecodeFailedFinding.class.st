"
I am a warning finding that the data of a stream could not be decoded, either by the scanner (FlateDecode failed) or by the backend.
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
