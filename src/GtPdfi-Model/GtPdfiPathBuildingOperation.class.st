"
I am an operation that builds the current path; path construction and clipping operations are my subclasses. My effect operation is the first path painting operation after me, and my painting operation is a GtPdfiNoOperation when there is none.
"
Class {
	#name : 'GtPdfiPathBuildingOperation',
	#superclass : 'GtPdfiOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'effects' }
GtPdfiPathBuildingOperation >> effectOperations [
	"INSTRUCTIONS §14.3: the first path painting operation after it in the source, or none"
	^self followingOperations
		detect: [:each | each isPathPainting]
		ifFound: [:each | Array with: each]
		ifNone: [#()]
]

{ #category : 'views' }
GtPdfiPathBuildingOperation >> gtPaintedByFor: aView [
	<gtView>
	^(aView forward)
		title: 'Painted by';
		question: 'Where on the page is the path that this operation helps build painted?';
		priority: 2;
		object: [self paintingOperation];
		view: #gtRenderedFor:
]

{ #category : 'testing' }
GtPdfiPathBuildingOperation >> isPathBuilding [
	^true
]

{ #category : 'effects' }
GtPdfiPathBuildingOperation >> paintingOperation [
	^self effectOperations ifEmpty: [GtPdfiNoOperation new]
		ifNotEmpty: [:operations | operations first]
]
