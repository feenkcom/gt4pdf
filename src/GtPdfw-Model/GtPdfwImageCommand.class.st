"
I draw an image into a rectangle of the current user space.
"
Class {
	#name : 'GtPdfwImageCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'image',
		'rectangle'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwImageCommand class >> image: anImage in: aRectangle [
	^self new setImage: anImage rectangle: aRectangle
]

{ #category : 'accessing' }
GtPdfwImageCommand >> bounds [
	^rectangle
]

{ #category : 'accessing' }
GtPdfwImageCommand >> description [
	^'image ' , image sizeDescription , ' in '
		, (GtPdfwDescriptionText rectangle: rectangle)
]

{ #category : 'executing' }
GtPdfwImageCommand >> executeOn: aTarget [
	aTarget executeImage: self
]

{ #category : 'accessing' }
GtPdfwImageCommand >> image [
	^image
]

{ #category : 'nesting' }
GtPdfwImageCommand >> innerNesting [
	^1
]

{ #category : 'testing' }
GtPdfwImageCommand >> isContent [
	^true
]

{ #category : 'accessing' }
GtPdfwImageCommand >> placement [
	"PDF 32000-1 §8.9.4: an image fills the unit square, so the matrix maps it onto the rectangle"
	^GtPdfwMatrix
		a: rectangle width
		b: 0
		c: 0
		d: rectangle height
		e: rectangle origin x
		f: rectangle origin y
]

{ #category : 'previewing' }
GtPdfwImageCommand >> previewOn: aPreviewPainter [
	aPreviewPainter drawImage: self
]

{ #category : 'accessing' }
GtPdfwImageCommand >> rectangle [
	^rectangle
]

{ #category : 'initialization' }
GtPdfwImageCommand >> setImage: anImage rectangle: aRectangle [
	image := anImage.
	rectangle := aRectangle
]
