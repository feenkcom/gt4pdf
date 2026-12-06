"
I settle a Bloc element in a scripter, measure its bounds and let a figure policy draw it; I answer the figure.
"
Class {
	#name : 'GtPdfwElementFigure',
	#superclass : 'Object',
	#instVars : [
		'element',
		'width',
		'height',
		'pointsPerPixel',
		'identity',
		'policy'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwElementFigure class >> element: anElement width: aWidth height: aHeight pointsPerPixel: aNumber identity: aByteArray policy: aFigurePolicy [
	"An empty identity lets the image take the MD5 of its samples (§W5.4)"
	^(self new
		setElement: anElement
		width: aWidth
		height: aHeight
		pointsPerPixel: aNumber
		identity: aByteArray
		policy: aFigurePolicy) figure
]

{ #category : 'instance creation' }
GtPdfwElementFigure class >> element: anElement width: aNumber policy: aFigurePolicy [
	"WRITER.md §W11.7: a figure of anElement settled in a space aNumber logical pixels wide, as wide as the A4 frame"
	^self
		element: anElement
		width: aNumber
		height: 300
		pointsPerPixel: GtPdfwPageTemplate a4 frameWidth / aNumber
		identity: ByteArray new
		policy: aFigurePolicy
]

{ #category : 'building' }
GtPdfwElementFigure >> bounds [
	"As BlExporter>>computeBounds: the local bounds with effects, in the parent's coordinates"
	| local |
	element forceLayout.
	local := (element effectBounds: BlBounds new)
				merge: element boundsInLocal;
				merge: element visualBounds.
	^element localBoundsToParent: local copy
]

{ #category : 'building' }
GtPdfwElementFigure >> figure [
	"WRITER.md §W11.7: an error while settling or drawing gives a failed figure"
	^[self settledFigure] on: Error
		do: [:anError | GtPdfwFigurePlaceholder reason: anError description]
]

{ #category : 'building' }
GtPdfwElementFigure >> handledErrorDo: aBlock [
	"Evaluates aBlock with the first error that an element of the figure handled, if any"
	element withAllChildrenBreadthFirstDo: 
			[:each |
			each errorHandler errors
				ifNotEmpty: [:theErrors | ^aBlock value: theErrors first error]]
]

{ #category : 'initialization' }
GtPdfwElementFigure >> setElement: anElement width: aWidth height: aHeight pointsPerPixel: aNumber identity: aByteArray policy: aFigurePolicy [
	element := anElement.
	width := aWidth.
	height := aHeight.
	pointsPerPixel := aNumber.
	identity := aByteArray.
	policy := aFigurePolicy
]

{ #category : 'building' }
GtPdfwElementFigure >> settle [
	"WRITER.md §W11.7: in a scripter; a pulse timeout is a problem and the element is used as it is"
	| scripter |
	element removeFromParent.
	scripter := BlScripter new.
	scripter maxPulseElapsedTime: 60 seconds.
	scripter space extent: width @ height.
	^
	[(scripter set)
		element: [element];
		play.
	#()]
			on: BlDevScripterPulseTimeoutError
			do: [:aTimeout | {GtPdfwFigureTimeout ofElement}]
]

{ #category : 'building' }
GtPdfwElementFigure >> settledFigure [
	"Outside examples Bloc handles an element's error itself (BlErrorHandler>>with:do:failed:: a gray box instead of the element), so the errors it kept are checked after settling and after drawing"
	| problems figure |
	problems := self settle.
	self
		handledErrorDo: [:anError | ^GtPdfwFigurePlaceholder reason: anError description].
	figure := policy
				figureOfElement: element
				bounds: self bounds
				pointsPerPixel: pointsPerPixel
				identity: identity.
	self
		handledErrorDo: [:anError | ^GtPdfwFigurePlaceholder reason: anError description].
	^figure withProblems: problems
]
