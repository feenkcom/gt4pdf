"
I am an error finding, added by GtPdfiScanner, that a startxref offset or a /Prev offset does not point to the start of an xref section. The first startxref of a linearized file is not checked.
"
Class {
	#name : 'GtPdfiStartxrefMismatchFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiStartxrefMismatchFinding >> severity [
	^GtPdfiError new
]
