"
I am a path of the recording canvas: a GtPdfw path and its fill rule.
"
Class {
	#name : 'GtPdfwSpartaPath',
	#superclass : 'Object',
	#traits : 'TSpartaPath',
	#classTraits : 'TSpartaPath classTrait',
	#instVars : [
		'path',
		'rule'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwSpartaPath class >> path: aGtPdfwPath rule: aFillRule [
	^self new setPath: aGtPdfwPath rule: aFillRule
]

{ #category : 'geometry' }
GtPdfwSpartaPath >> containsPoint: aPoint on: aSpartaCanvas [
	"Only Bloc's hit testing asks; recording draws nothing that needs it"
	^path bounds containsPoint: aPoint
]

{ #category : 'accessing' }
GtPdfwSpartaPath >> path [
	^path
]

{ #category : 'printing' }
GtPdfwSpartaPath >> printOn: aStream [
	aStream
		nextPutAll: 'sparta ';
		nextPutAll: path description
]

{ #category : 'accessing' }
GtPdfwSpartaPath >> rule [
	^rule
]

{ #category : 'initialization' }
GtPdfwSpartaPath >> setPath: aGtPdfwPath rule: aFillRule [
	path := aGtPdfwPath.
	rule := aFillRule
]

{ #category : 'geometry' }
GtPdfwSpartaPath >> strokeContainsPoint: aPoint options: aStrokeOptions on: aSpartaCanvas [
	^(self strokedBoundsOn: aSpartaCanvas with: aStrokeOptions)
		containsPoint: aPoint
]

{ #category : 'geometry' }
GtPdfwSpartaPath >> strokedBoundsOn: aSpartaCanvas with: aStrokeOptions [
	^path bounds expandBy: aStrokeOptions width / 2
]
