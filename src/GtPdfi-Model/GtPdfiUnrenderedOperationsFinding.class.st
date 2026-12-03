"
I am a warning finding, added by GtPdfiSourceRendering, that some units expected from the operations of a content source were not rendered by the backend.
"
Class {
	#name : 'GtPdfiUnrenderedOperationsFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiUnrenderedOperationsFinding >> severity [
	^GtPdfiWarning new
]
