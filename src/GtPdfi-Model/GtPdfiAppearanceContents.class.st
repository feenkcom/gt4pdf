"
I am the content source of an annotation's appearance stream, a form XObject. I use the form's own /Resources or none, and start with a CTM that maps the /BBox, transformed by /Matrix, onto the annotation /Rect. I belong to the rendering of the annotation's page.
"
Class {
	#name : 'GtPdfiAppearanceContents',
	#superclass : 'GtPdfiContentSource',
	#instVars : [
		'annotation',
		'form'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiAppearanceContents class >> annotation: anAnnotation form: aFormXObject [
	^self new setAnnotation: anAnnotation form: aFormXObject
]

{ #category : 'accessing' }
GtPdfiAppearanceContents >> annotation [
	^annotation
]

{ #category : 'initialization' }
GtPdfiAppearanceContents >> appearanceState [
	"PDF 32000-1 §12.5.5: the /BBox transformed by /Matrix is mapped onto the annotation /Rect"
	| box rect scaleX scaleY |
	box := form bbox transformedBy: form matrix.
	rect := annotation rect.
	(box isPresent and: [rect isPresent])
		ifFalse: [^GtPdfiGraphicsState ctm: form matrix].
	box := box normalized.
	rect := rect normalized.
	scaleX := box width = 0 ifTrue: [1] ifFalse: [rect width / box width].
	scaleY := box height = 0 ifTrue: [1] ifFalse: [rect height / box height].
	^GtPdfiGraphicsState
		ctm: (form matrix multipliedBy: (GtPdfiMatrix
						a: scaleX
						b: 0
						c: 0
						d: scaleY
						e: rect left - (box left * scaleX)
						f: rect top - (box top * scaleY)))
]

{ #category : 'accessing' }
GtPdfiAppearanceContents >> form [
	^form
]

{ #category : 'attribution' }
GtPdfiAppearanceContents >> rendering [
	^annotation page rendering
]

{ #category : 'initialization' }
GtPdfiAppearanceContents >> setAnnotation: anAnnotation form: aFormXObject [
	"INSTRUCTIONS §7.1: an appearance uses its own /Resources or none"
	annotation := anAnnotation.
	form := aFormXObject.
	self
		setDocument: anAnnotation document
		resources: (aFormXObject
				resourcesOr: (GtPdfiResources emptyFor: anAnnotation document))
		bytes: aFormXObject decodedBytes
		depth: 0.
	self buildFrom: self appearanceState
]

{ #category : 'accessing' }
GtPdfiAppearanceContents >> summaryItems [
	^
	{'Annotation' -> annotation.
	'Appearance stream' -> form}
]

{ #category : 'accessing' }
GtPdfiAppearanceContents >> title [
	^'appearance ' , form object number printString , ' of '
		, annotation printString
]
