"
I am a warning finding about the syntax of a content stream, added by GtPdfiContentTokenizer: unreadable bytes that were skipped, operands left without an operator at the end, or an inline image without EI.
"
Class {
	#name : 'GtPdfiContentSyntaxFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiContentSyntaxFinding >> severity [
	^GtPdfiWarning new
]
