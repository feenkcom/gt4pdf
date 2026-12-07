"
I draw a form under a transform.
"
Class {
	#name : 'GtPdfwFormCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'form',
		'transform'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFormCommand class >> form: aForm transform: aMatrix [
	^self new setForm: aForm transform: aMatrix
]

{ #category : 'accessing' }
GtPdfwFormCommand >> bounds [
	"The form's bounds under its transform, as the rectangle of the four transformed corners"
	^Rectangle encompassing: (form bounds corners
				collect: [:each | transform transform: each])
]

{ #category : 'accessing' }
GtPdfwFormCommand >> description [
	^'form ' , form commands size printString , ' commands matrix '
		, transform description
]

{ #category : 'executing' }
GtPdfwFormCommand >> executeOn: aTarget [
	aTarget executeForm: self
]

{ #category : 'accessing' }
GtPdfwFormCommand >> form [
	^form
]

{ #category : 'nesting' }
GtPdfwFormCommand >> innerNesting [
	"The q around Do, then the nesting of the form's own content"
	^1 + form nestingDepth
]

{ #category : 'testing' }
GtPdfwFormCommand >> isContent [
	^true
]

{ #category : 'previewing' }
GtPdfwFormCommand >> previewOn: aPreviewPainter [
	aPreviewPainter drawForm: self
]

{ #category : 'initialization' }
GtPdfwFormCommand >> setForm: aForm transform: aMatrix [
	form := aForm.
	transform := aMatrix
]

{ #category : 'accessing' }
GtPdfwFormCommand >> transform [
	^transform
]
