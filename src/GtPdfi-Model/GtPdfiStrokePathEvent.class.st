"
I represent a strokePath call recorded by the backend: a path stroked with a line width and a colour in a colour space, with alpha. My unit kind is strokePath and I draw myself as the stroked path.
"
Class {
	#name : 'GtPdfiStrokePathEvent',
	#superclass : 'GtPdfiPathEvent',
	#instVars : [
		'lineWidth',
		'colorSpace',
		'color',
		'alpha'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiStrokePathEvent class >> path: aPath bbox: aRect lineWidth: aNumber colorSpace: aColorSpace color: aColor alpha: anAlpha [
	^(self new setPath: aPath bbox: aRect)
		setLineWidth: aNumber
		colorSpace: aColorSpace
		color: aColor
		alpha: anAlpha
]

{ #category : 'accessing' }
GtPdfiStrokePathEvent >> alpha [
	^alpha
]

{ #category : 'accessing' }
GtPdfiStrokePathEvent >> color [
	^color
]

{ #category : 'accessing' }
GtPdfiStrokePathEvent >> colorSpace [
	^colorSpace
]

{ #category : 'accessing' }
GtPdfiStrokePathEvent >> details [
	^colorSpace printString , ' ' , color printString , ' width '
		, lineWidth printString
]

{ #category : 'views' }
GtPdfiStrokePathEvent >> drawOn: aContainer bounds: aRect [
	path isEmpty ifTrue: [^self].
	aContainer addChild: ((GtPdfiViewSupport pathElement: path bounds: aRect)
				background: Color transparent;
				border: (BlBorder paint: (GtPdfiViewSupport colorFrom: color)
							width: (lineWidth max: 0.5)))
]

{ #category : 'views' }
GtPdfiStrokePathEvent >> geometryItems [
	^super geometryItems , 
			{'Line width' -> lineWidth.
			'Colour space' -> colorSpace.
			'Colour' -> color.
			'Alpha' -> alpha}
]

{ #category : 'accessing' }
GtPdfiStrokePathEvent >> kindName [
	^'strokePath'
]

{ #category : 'accessing' }
GtPdfiStrokePathEvent >> lineWidth [
	^lineWidth
]

{ #category : 'initialization' }
GtPdfiStrokePathEvent >> setLineWidth: aNumber colorSpace: aColorSpace color: aColor alpha: anAlpha [
	lineWidth := aNumber.
	colorSpace := aColorSpace.
	color := aColor.
	alpha := anAlpha
]

{ #category : 'attribution' }
GtPdfiStrokePathEvent >> unitKind [
	^GtPdfiUnitKind strokePath
]
