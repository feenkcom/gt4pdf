"
I represent a fillShade call recorded by the backend, with its transformation matrix and alpha. The event carries no box, so my area is the whole page bounds. My unit kind is shading.
"
Class {
	#name : 'GtPdfiShadingEvent',
	#superclass : 'GtPdfiEvent',
	#instVars : [
		'ctm',
		'alpha'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiShadingEvent class >> ctm: aMatrix alpha: anAlpha [
	^self new setCtm: aMatrix alpha: anAlpha
]

{ #category : 'accessing' }
GtPdfiShadingEvent >> alpha [
	^alpha
]

{ #category : 'areas' }
GtPdfiShadingEvent >> areaWithin: aPageBounds [
	"INSTRUCTIONS §7.7: MuPDF does not report the shaded area"
	^aPageBounds asArea
]

{ #category : 'accessing' }
GtPdfiShadingEvent >> ctm [
	^ctm
]

{ #category : 'views' }
GtPdfiShadingEvent >> geometryItems [
	^super geometryItems , 
			{'CTM' -> ctm.
			'Alpha' -> alpha}
]

{ #category : 'accessing' }
GtPdfiShadingEvent >> kindName [
	^'shading'
]

{ #category : 'initialization' }
GtPdfiShadingEvent >> setCtm: aMatrix alpha: anAlpha [
	ctm := aMatrix.
	alpha := anAlpha
]

{ #category : 'attribution' }
GtPdfiShadingEvent >> unitKind [
	^GtPdfiUnitKind shading
]
