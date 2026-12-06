"
I build a GtPdfwPath from moveTo:, lineTo:, curveTo:via:and:, close and rectangle:.
"
Class {
	#name : 'GtPdfwPathBuilder',
	#superclass : 'Object',
	#instVars : [
		'segments'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'building' }
GtPdfwPathBuilder >> close [
	segments add: GtPdfwCloseSegment new
]

{ #category : 'building' }
GtPdfwPathBuilder >> curveTo: anEndPoint via: aControl1 and: aControl2 [
	segments
		add: (GtPdfwCurveSegment to: anEndPoint via: aControl1 and: aControl2)
]

{ #category : 'initialization' }
GtPdfwPathBuilder >> initialize [
	super initialize.
	segments := OrderedCollection new
]

{ #category : 'building' }
GtPdfwPathBuilder >> lineTo: aPoint [
	segments add: (GtPdfwLineSegment point: aPoint)
]

{ #category : 'building' }
GtPdfwPathBuilder >> moveTo: aPoint [
	segments add: (GtPdfwMoveSegment point: aPoint)
]

{ #category : 'accessing' }
GtPdfwPathBuilder >> path [
	^GtPdfwPath segments: segments
]

{ #category : 'building' }
GtPdfwPathBuilder >> rectangle: aRectangle [
	segments add: (GtPdfwRectangleSegment rectangle: aRectangle)
]
