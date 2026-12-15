"
I define a named destination on the current page at a top y.
"
Class {
	#name : 'GtPdfwDestinationCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'name',
		'top'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDestinationCommand class >> name: aString top: aNumber [
	^self new setName: aString top: aNumber
]

{ #category : 'accessing' }
GtPdfwDestinationCommand >> description [
	^'destination ' , (GtPdfwDescriptionText quoted: name) , ' top '
		, (GtPdfwDescriptionText real: top)
]

{ #category : 'executing' }
GtPdfwDestinationCommand >> executeOn: aTarget [
	aTarget executeDestination: self
]

{ #category : 'previewing' }
GtPdfwDestinationCommand >> highlightMatrixIn: aMatrix [
	"WRITER.md §W5.6: a destination top is a page y, never transformed by an enclosing group"
	^GtPdfwMatrix identity
]

{ #category : 'testing' }
GtPdfwDestinationCommand >> isContent [
	^true
]

{ #category : 'accessing' }
GtPdfwDestinationCommand >> name [
	^name
]

{ #category : 'previewing' }
GtPdfwDestinationCommand >> overlayOn: aPreviewPainter pageWidth: aNumber [
	aPreviewPainter drawDestinationOverlay: self pageWidth: aNumber
]

{ #category : 'initialization' }
GtPdfwDestinationCommand >> setName: aString top: aNumber [
	name := aString.
	top := aNumber
]

{ #category : 'accessing' }
GtPdfwDestinationCommand >> top [
	^top
]
