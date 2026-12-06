"
I draw a page preview on my Sparta canvas: a white page, its fills, strokes, glyph outlines, images and forms, under one flip and scale. A click shows or hides the overlay of link rectangles and destination markers.
"
Class {
	#name : 'GtPdfwPagePreviewElement',
	#superclass : 'BlElement',
	#instVars : [
		'preview',
		'pixelsPerPoint',
		'showsOverlay'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPagePreviewElement class >> preview: aPagePreview [
	"WRITER.md §W10.1: 400 pixels wide by default"
	^self new setPreview: aPagePreview
		pixelsPerPoint: 400 / aPagePreview pageSize width
]

{ #category : 'drawing' }
GtPdfwPagePreviewElement >> drawOnSpartaCanvas: aCanvas [
	super drawOnSpartaCanvas: aCanvas.
	(GtPdfwPreviewPainter canvas: aCanvas)
		drawPreview: preview
		scale: pixelsPerPoint
		showingOverlay: showsOverlay
]

{ #category : 'accessing' }
GtPdfwPagePreviewElement >> pixelsPerPoint [
	^pixelsPerPoint
]

{ #category : 'accessing' }
GtPdfwPagePreviewElement >> pixelsPerPoint: aNumber [
	"WRITER.md §W10.1: the height is the width times the page's height over its width"
	pixelsPerPoint := aNumber.
	self size: (preview pageSize width * aNumber) asFloat
				@ (preview pageSize height * aNumber) asFloat
]

{ #category : 'accessing' }
GtPdfwPagePreviewElement >> preview [
	^preview
]

{ #category : 'initialization' }
GtPdfwPagePreviewElement >> setPreview: aPagePreview pixelsPerPoint: aNumber [
	preview := aPagePreview.
	showsOverlay := true.
	self pixelsPerPoint: aNumber.
	self addEventHandlerOn: BlClickEvent do: [:anEvent | self toggleOverlay]
]

{ #category : 'accessing' }
GtPdfwPagePreviewElement >> showsOverlay: aBoolean [
	showsOverlay := aBoolean.
	self invalidate
]

{ #category : 'accessing' }
GtPdfwPagePreviewElement >> toggleOverlay [
	self showsOverlay: showsOverlay not
]
