"
I answer the owners of the matched units of a rendering whose area contains a device-space point, topmost first and each owner once. GtPdfiRendering creates me, and a click on its rendered page spawns me.
"
Class {
	#name : 'GtPdfiPointQuery',
	#superclass : 'Object',
	#instVars : [
		'rendering',
		'point',
		'owners'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPointQuery class >> rendering: aRendering point: aPoint [
	^self new setRendering: aRendering point: aPoint
]

{ #category : 'views' }
GtPdfiPointQuery >> gtOwnersFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		owners: [owners]
		on: aView
		title: 'Owners'
		priority: 10)
		question: 'Which operations own the rendered units at this point, topmost first?';
		yourself
]

{ #category : 'accessing' }
GtPdfiPointQuery >> owners [
	^owners
]

{ #category : 'accessing' }
GtPdfiPointQuery >> point [
	^point
]

{ #category : 'printing' }
GtPdfiPointQuery >> printOn: aStream [
	aStream
		nextPutAll: 'at ';
		print: point;
		nextPutAll: ': ';
		print: owners size;
		nextPutAll: ' owners'
]

{ #category : 'accessing' }
GtPdfiPointQuery >> rendering [
	^rendering
]

{ #category : 'initialization' }
GtPdfiPointQuery >> setRendering: aRendering point: aPoint [
	"INSTRUCTIONS §7.7: the owners of the units whose area contains the point, topmost (last drawn) first, each once"
	| found |
	rendering := aRendering.
	point := aPoint.
	found := OrderedCollection new.
	aRendering matches reverseDo: 
			[:each |
			((each actual area containsPoint: aPoint)
				and: [(found anySatisfy: [:owner | owner == each owner]) not])
					ifTrue: [found add: each owner]].
	owners := found asArray
]
