"
I am a warning finding, added by GtPdfiScanner, that the /Length of a stream is missing, cannot be resolved or does not end at endstream, so its data was taken up to the first endstream.
"
Class {
	#name : 'GtPdfiStreamLengthFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiStreamLengthFinding >> severity [
	^GtPdfiWarning new
]
