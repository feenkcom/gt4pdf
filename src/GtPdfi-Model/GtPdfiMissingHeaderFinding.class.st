"
I am an error finding, added by GtPdfiScanner, that no %PDF-x.y header occurs in the first 1024 bytes of the file.
"
Class {
	#name : 'GtPdfiMissingHeaderFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMissingHeaderFinding >> severity [
	^GtPdfiError new
]
