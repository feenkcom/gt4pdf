"
I am an error finding, added by GtPdfiScanner, that an xref entry does not match the scanned objects: no object of its number and generation starts at the declared offset, or its object stream has no object of its number at the declared index.
"
Class {
	#name : 'GtPdfiXrefOffsetDriftFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiXrefOffsetDriftFinding >> severity [
	^GtPdfiError new
]
