"
I am an info finding, added by GtPdfiAnnotation, that a visible annotation has no appearance stream while the backend rendered something for it, so the backend synthesized the appearance.
"
Class {
	#name : 'GtPdfiSynthesizedAppearanceFinding',
	#superclass : 'GtPdfiFinding',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiSynthesizedAppearanceFinding >> severity [
	^GtPdfiInfo new
]
