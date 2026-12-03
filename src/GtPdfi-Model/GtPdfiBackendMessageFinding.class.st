"
I am an info finding, added by GtPdfiDump, that carries one distinct line the backend wrote to stderr. MuPDF error lines about object numbers that the dump lists as missing are left out.
"
Class {
	#name : 'GtPdfiBackendMessageFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiBackendMessageFinding >> severity [
	^GtPdfiInfo new
]
