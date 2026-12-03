"
I am an error finding that the backend failed: either it crashed on a page (added by GtPdfiFailedPageDump), or no dump of the document is available and I carry one of the failure messages of GtPdfiNoDump.
"
Class {
	#name : 'GtPdfiBackendFailedFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiBackendFailedFinding >> severity [
	^GtPdfiError new
]
