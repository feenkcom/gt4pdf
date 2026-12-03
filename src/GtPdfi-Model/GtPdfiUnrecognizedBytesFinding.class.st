"
I am a warning finding, added by GtPdfiScanner with each GtPdfiUnrecognizedSegment, giving the size and offset of bytes that start no known construct.
"
Class {
	#name : 'GtPdfiUnrecognizedBytesFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiUnrecognizedBytesFinding >> severity [
	^GtPdfiWarning new
]
