"
I stroke a path with a colour and a stroke style.
"
Class {
	#name : 'GtPdfwStrokeCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'path',
		'color',
		'style'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwStrokeCommand class >> path: aPath color: aColor style: aStrokeStyle [
	aPath ensurePaintable.
	^self new setPath: aPath color: aColor style: aStrokeStyle
]

{ #category : 'accessing' }
GtPdfwStrokeCommand >> bounds [
	^path bounds expandBy: style width / 2
]

{ #category : 'accessing' }
GtPdfwStrokeCommand >> color [
	^color
]

{ #category : 'accessing' }
GtPdfwStrokeCommand >> description [
	"WRITER.md §W6.2: alpha, cap, join and dash after the width, only when they differ from the default"
	^'stroke ' , path description , ' ' , (GtPdfwDescriptionText rgbOf: color)
		, ' ' , style widthDescription
		, (GtPdfwDescriptionText alphaPartOf: color) , style optionalDescription
]

{ #category : 'executing' }
GtPdfwStrokeCommand >> executeOn: aTarget [
	aTarget executeStroke: self
]

{ #category : 'testing' }
GtPdfwStrokeCommand >> isContent [
	^true
]

{ #category : 'accessing' }
GtPdfwStrokeCommand >> path [
	^path
]

{ #category : 'previewing' }
GtPdfwStrokeCommand >> previewOn: aPreviewPainter [
	aPreviewPainter drawStroke: self
]

{ #category : 'initialization' }
GtPdfwStrokeCommand >> setPath: aPath color: aColor style: aStrokeStyle [
	path := aPath.
	color := aColor.
	style := aStrokeStyle
]

{ #category : 'accessing' }
GtPdfwStrokeCommand >> style [
	^style
]
