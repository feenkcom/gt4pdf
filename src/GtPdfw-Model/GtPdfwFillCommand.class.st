"
I fill a path with a colour and a fill rule.
"
Class {
	#name : 'GtPdfwFillCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'path',
		'color',
		'rule'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFillCommand class >> path: aPath color: aColor rule: aFillRule [
	aPath ensurePaintable.
	^self new setPath: aPath color: aColor rule: aFillRule
]

{ #category : 'accessing' }
GtPdfwFillCommand >> bounds [
	^path bounds
]

{ #category : 'accessing' }
GtPdfwFillCommand >> color [
	^color
]

{ #category : 'accessing' }
GtPdfwFillCommand >> description [
	^'fill ' , path description , rule descriptionPart , ' '
		, (GtPdfwDescriptionText rgbOf: color)
			, (GtPdfwDescriptionText alphaPartOf: color)
]

{ #category : 'executing' }
GtPdfwFillCommand >> executeOn: aTarget [
	aTarget executeFill: self
]

{ #category : 'testing' }
GtPdfwFillCommand >> isContent [
	^true
]

{ #category : 'accessing' }
GtPdfwFillCommand >> path [
	^path
]

{ #category : 'previewing' }
GtPdfwFillCommand >> previewOn: aPreviewPainter [
	aPreviewPainter drawFill: self
]

{ #category : 'accessing' }
GtPdfwFillCommand >> rule [
	^rule
]

{ #category : 'initialization' }
GtPdfwFillCommand >> setPath: aPath color: aColor rule: aFillRule [
	path := aPath.
	color := aColor.
	rule := aFillRule
]
