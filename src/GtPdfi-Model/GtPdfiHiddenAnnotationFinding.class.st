"
I am an info finding, added by GtPdfiAnnotation, that an annotation is hidden because its /F flags set Hidden or NoView.
"
Class {
	#name : 'GtPdfiHiddenAnnotationFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiHiddenAnnotationFinding >> severity [
	^GtPdfiInfo new
]
