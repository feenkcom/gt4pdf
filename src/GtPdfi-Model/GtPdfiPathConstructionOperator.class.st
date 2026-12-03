"
I am a path construction operator: m, l, c, v, y, h or re. I hold a path geometry that answers the points an operation adds; my operations are GtPdfiPathConstructionOperation instances.
"
Class {
	#name : 'GtPdfiPathConstructionOperator',
	#superclass : 'GtPdfiOperator',
	#instVars : [
		'geometry'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiPathConstructionOperator class >> familyName [
	^'path construction'
]

{ #category : 'instance creation' }
GtPdfiPathConstructionOperator class >> name: aString description: aDescription operands: anOperandNames geometry: aPathGeometry [
	^(self name: aString description: aDescription operands: anOperandNames)
		setGeometry: aPathGeometry
]

{ #category : 'vocabulary' }
GtPdfiPathConstructionOperator class >> operators [
	^
	{self
		name: 'm'
		description: 'begin a new subpath'
		operands: 'x y'
		geometry: GtPdfiPointsGeometry new.
	self
		name: 'l'
		description: 'append a straight line'
		operands: 'x y'
		geometry: GtPdfiPointsGeometry new.
	self
		name: 'c'
		description: 'append a cubic curve'
		operands: 'x1 y1 x2 y2 x3 y3'
		geometry: GtPdfiPointsGeometry new.
	self
		name: 'v'
		description: 'append a cubic curve whose first control point is the current point'
		operands: 'x2 y2 x3 y3'
		geometry: GtPdfiPointsGeometry new.
	self
		name: 'y'
		description: 'append a cubic curve whose second control point is its end point'
		operands: 'x1 y1 x3 y3'
		geometry: GtPdfiPointsGeometry new.
	self
		name: 'h'
		description: 'close the current subpath'
		operands: ''
		geometry: GtPdfiClosePathGeometry new.
	self
		name: 're'
		description: 'append a rectangle'
		operands: 'x y width height'
		geometry: GtPdfiRectangleGeometry new}
]

{ #category : 'accessing' }
GtPdfiPathConstructionOperator >> geometry [
	^geometry
]

{ #category : 'operation types' }
GtPdfiPathConstructionOperator >> operationClass [
	^GtPdfiPathConstructionOperation
]

{ #category : 'initialization' }
GtPdfiPathConstructionOperator >> setGeometry: aPathGeometry [
	geometry := aPathGeometry
]
