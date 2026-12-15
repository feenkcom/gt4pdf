"
I add a link annotation over a rectangle in page coordinates, to a URI or a named destination.
"
Class {
	#name : 'GtPdfwLinkCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'rectangle',
		'target'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLinkCommand class >> rectangle: aRectangle target: aLinkTarget [
	^self new setRectangle: aRectangle target: aLinkTarget
]

{ #category : 'accessing' }
GtPdfwLinkCommand >> bounds [
	^rectangle
]

{ #category : 'accessing' }
GtPdfwLinkCommand >> description [
	^'link ' , (GtPdfwDescriptionText rectangle: rectangle) , ' '
		, target description
]

{ #category : 'executing' }
GtPdfwLinkCommand >> executeOn: aTarget [
	aTarget executeLink: self
]

{ #category : 'previewing' }
GtPdfwLinkCommand >> highlightMatrixIn: aMatrix [
	"WRITER.md §W5.6: a link rectangle is in page coordinates, never transformed by an enclosing group"
	^GtPdfwMatrix identity
]

{ #category : 'testing' }
GtPdfwLinkCommand >> isContent [
	^true
]

{ #category : 'previewing' }
GtPdfwLinkCommand >> overlayOn: aPreviewPainter pageWidth: aNumber [
	aPreviewPainter drawLinkOverlay: self
]

{ #category : 'accessing' }
GtPdfwLinkCommand >> rectangle [
	^rectangle
]

{ #category : 'initialization' }
GtPdfwLinkCommand >> setRectangle: aRectangle target: aLinkTarget [
	rectangle := aRectangle.
	target := aLinkTarget
]

{ #category : 'accessing' }
GtPdfwLinkCommand >> target [
	^target
]
