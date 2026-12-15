"
I decide how an element figure is drawn: as a raster image, as a vector form, or not at all (WRITER.md §W11.7, §W11.8).
"
Class {
	#name : 'GtPdfwFigurePolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'accessing' }
GtPdfwFigurePolicy >> cacheName [
	"WRITER.md §W11.7: the policy class name is part of the figure-cache key"
	^self class name
]

{ #category : 'drawing' }
GtPdfwFigurePolicy >> figureOfElement: anElement bounds: aBlBounds pointsPerPixel: aNumber identity: aByteArray [
	"Answer a figure of a settled element drawn within aBlBounds (its parent's coordinates)"
	self subclassResponsibility
]

{ #category : 'testing' }
GtPdfwFigurePolicy >> ifExporting: anExportingBlock ifNot: aNotExportingBlock [
	self subclassResponsibility
]

{ #category : 'drawing' }
GtPdfwFigurePolicy >> naturalSizeOf: aBlBounds pointsPerPixel: aNumber [
	"WRITER.md §W11.7: the bounds in logical pixels × points per pixel, exact (to a thousandth of a pixel)"
	^((aBlBounds width * 1000) rounded / 1000 * aNumber)
		@ ((aBlBounds height * 1000) rounded / 1000 * aNumber)
]

{ #category : 'printing' }
GtPdfwFigurePolicy >> printOn: aStream [
	aStream nextPutAll: self class name
]

{ #category : 'accessing' }
GtPdfwFigurePolicy >> scale [
	"Pixels per logical pixel"
	self subclassResponsibility
]
