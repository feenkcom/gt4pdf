"
I am a warning finding that a content stream uses a resource that cannot be found: an XObject not in the resources, a font not in the resources, or text shown before any Tf.
"
Class {
	#name : 'GtPdfiUnresolvedResourceFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiUnresolvedResourceFinding >> severity [
	^GtPdfiWarning new
]
