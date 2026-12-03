"
I am an error finding, added by GtPdfiPageDump, that the operators tokenized from the contents of a page differ from the operator names the backend reports for it; the description gives the first differing index.
"
Class {
	#name : 'GtPdfiOperatorCrossCheckFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiOperatorCrossCheckFinding >> severity [
	^GtPdfiError new
]
