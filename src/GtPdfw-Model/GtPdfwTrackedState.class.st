"
I am the tracked graphics state: fill and stroke colour and alpha, the stroke style, and the font with its size.
"
Class {
	#name : 'GtPdfwTrackedState',
	#superclass : 'Object',
	#instVars : [
		'fillColor',
		'strokeColor',
		'fillAlpha',
		'strokeAlpha',
		'lineWidth',
		'lineCap',
		'lineJoin',
		'dash',
		'font',
		'unknown'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTrackedState class >> initial [
	"PDF 32000-1 §8.4.1: black fill and stroke, alpha 1, width 1, butt caps, miter joins, solid lines"
	^self new
		setFillColor: #(0 0 0)
		strokeColor: #(0 0 0)
		fillAlpha: 1
		strokeAlpha: 1
		strokeStyle: GtPdfwStrokeStyle default
]

{ #category : 'instance creation' }
GtPdfwTrackedState class >> unknown [
	"WRITER.md §W6.4: a form starts from an unknown state, so the first value of each is always written"
	^self new setUnknown
]

{ #category : 'accessing' }
GtPdfwTrackedState >> dash [
	^dash
]

{ #category : 'accessing' }
GtPdfwTrackedState >> dash: aDash [
	dash := aDash
]

{ #category : 'accessing' }
GtPdfwTrackedState >> fillAlpha [
	^fillAlpha
]

{ #category : 'accessing' }
GtPdfwTrackedState >> fillAlpha: aNumber [
	fillAlpha := aNumber
]

{ #category : 'accessing' }
GtPdfwTrackedState >> fillColor [
	^fillColor
]

{ #category : 'accessing' }
GtPdfwTrackedState >> fillColor: anArray [
	fillColor := anArray
]

{ #category : 'accessing' }
GtPdfwTrackedState >> font [
	^font
]

{ #category : 'accessing' }
GtPdfwTrackedState >> font: anArray [
	font := anArray
]

{ #category : 'accessing' }
GtPdfwTrackedState >> fontDescription [
	^self text: font
		by: 
			[:each |
			each isEmpty
				ifTrue: ['none']
				ifFalse: ['/' , each first , ' ' , (GtPdfwDescriptionText real: each second)]]
]

{ #category : 'accessing' }
GtPdfwTrackedState >> lineCap [
	^lineCap
]

{ #category : 'accessing' }
GtPdfwTrackedState >> lineCap: aLineCap [
	lineCap := aLineCap
]

{ #category : 'accessing' }
GtPdfwTrackedState >> lineJoin [
	^lineJoin
]

{ #category : 'accessing' }
GtPdfwTrackedState >> lineJoin: aLineJoin [
	lineJoin := aLineJoin
]

{ #category : 'accessing' }
GtPdfwTrackedState >> lineWidth [
	^lineWidth
]

{ #category : 'accessing' }
GtPdfwTrackedState >> lineWidth: aNumber [
	lineWidth := aNumber
]

{ #category : 'printing' }
GtPdfwTrackedState >> printOn: aStream [
	aStream nextPutAll: 'graphics state'
]

{ #category : 'accessing' }
GtPdfwTrackedState >> properties [
	^
	{'Fill colour' -> (self text: fillColor
				by: [:each | 'rgb ' , (GtPdfwDescriptionText reals: each)]).
	'Stroke colour' -> (self text: strokeColor
				by: [:each | 'rgb ' , (GtPdfwDescriptionText reals: each)]).
	'Fill alpha'
		-> (self text: fillAlpha by: [:each | GtPdfwDescriptionText real: each]).
	'Stroke alpha'
		-> (self text: strokeAlpha by: [:each | GtPdfwDescriptionText real: each]).
	'Line width'
		-> (self text: lineWidth by: [:each | GtPdfwDescriptionText real: each]).
	'Line cap' -> (self text: lineCap by: [:each | each operand printString]).
	'Line join'
		-> (self text: lineJoin by: [:each | each operand printString]).
	'Dash' -> (self text: dash by: [:each | each description]).
	'Font' -> self fontDescription}
]

{ #category : 'initialization' }
GtPdfwTrackedState >> setFillColor: aFillArray strokeColor: aStrokeArray fillAlpha: aFillAlpha strokeAlpha: aStrokeAlpha strokeStyle: aStrokeStyle [
	unknown := GtPdfwUnknownStateParameter new.
	fillColor := aFillArray.
	strokeColor := aStrokeArray.
	fillAlpha := aFillAlpha.
	strokeAlpha := aStrokeAlpha.
	lineWidth := aStrokeStyle width.
	lineCap := aStrokeStyle cap.
	lineJoin := aStrokeStyle join.
	dash := aStrokeStyle dash.
	font := #()
]

{ #category : 'initialization' }
GtPdfwTrackedState >> setUnknown [
	unknown := GtPdfwUnknownStateParameter new.
	fillColor := unknown.
	strokeColor := unknown.
	fillAlpha := unknown.
	strokeAlpha := unknown.
	lineWidth := unknown.
	lineCap := unknown.
	lineJoin := unknown.
	dash := unknown.
	font := unknown
]

{ #category : 'accessing' }
GtPdfwTrackedState >> strokeAlpha [
	^strokeAlpha
]

{ #category : 'accessing' }
GtPdfwTrackedState >> strokeAlpha: aNumber [
	strokeAlpha := aNumber
]

{ #category : 'accessing' }
GtPdfwTrackedState >> strokeColor [
	^strokeColor
]

{ #category : 'accessing' }
GtPdfwTrackedState >> strokeColor: anArray [
	strokeColor := anArray
]

{ #category : 'printing' }
GtPdfwTrackedState >> text: aValue by: aBlock [
	^aValue == unknown ifTrue: ['unknown'] ifFalse: [aBlock value: aValue]
]
