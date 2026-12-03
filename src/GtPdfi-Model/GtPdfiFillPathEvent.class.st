"
I represent a fillPath call recorded by the backend: a path filled with a colour in a colour space, with alpha and the even-odd flag. My unit kind is fillPath and I draw myself as the filled path.
"
Class {
	#name : 'GtPdfiFillPathEvent',
	#superclass : 'GtPdfiPathEvent',
	#instVars : [
		'evenOdd',
		'colorSpace',
		'color',
		'alpha'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFillPathEvent class >> evenOdd: aBoolean path: aPath bbox: aRect colorSpace: aColorSpace color: aColor alpha: anAlpha [
	^(self new setPath: aPath bbox: aRect)
		setEvenOdd: aBoolean
		colorSpace: aColorSpace
		color: aColor
		alpha: anAlpha
]

{ #category : 'accessing' }
GtPdfiFillPathEvent >> alpha [
	^alpha
]

{ #category : 'accessing' }
GtPdfiFillPathEvent >> color [
	^color
]

{ #category : 'accessing' }
GtPdfiFillPathEvent >> colorSpace [
	^colorSpace
]

{ #category : 'accessing' }
GtPdfiFillPathEvent >> details [
	^colorSpace printString , ' ' , color printString
		, (evenOdd ifTrue: [' even-odd'] ifFalse: [''])
]

{ #category : 'views' }
GtPdfiFillPathEvent >> drawOn: aContainer bounds: aRect [
	path isEmpty ifTrue: [^self].
	aContainer addChild: ((GtPdfiViewSupport pathElement: path bounds: aRect)
				background: ((GtPdfiViewSupport colorFrom: color) alpha: 0.6))
]

{ #category : 'accessing' }
GtPdfiFillPathEvent >> evenOdd [
	^evenOdd
]

{ #category : 'views' }
GtPdfiFillPathEvent >> geometryItems [
	^super geometryItems , 
			{'Even-odd' -> evenOdd.
			'Colour space' -> colorSpace.
			'Colour' -> color.
			'Alpha' -> alpha}
]

{ #category : 'accessing' }
GtPdfiFillPathEvent >> kindName [
	^'fillPath'
]

{ #category : 'initialization' }
GtPdfiFillPathEvent >> setEvenOdd: aBoolean colorSpace: aColorSpace color: aColor alpha: anAlpha [
	evenOdd := aBoolean.
	colorSpace := aColorSpace.
	color := aColor.
	alpha := anAlpha
]

{ #category : 'attribution' }
GtPdfiFillPathEvent >> unitKind [
	^GtPdfiUnitKind fillPath
]
