"
I am an operation of a clipping operator, W or W*. As a path building operation my effect is the next path painting operation, which applies the clip; my Clip view shows the path that operation paints, and a diff categorises my changes as clip.
"
Class {
	#name : 'GtPdfiClippingOperation',
	#superclass : 'GtPdfiPathBuildingOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiClippingOperation >> categoryNoun [
	^'clip'
]

{ #category : 'views' }
GtPdfiClippingOperation >> gtClipFor: aView [
	<gtView>
	^(aView forward)
		title: 'Clip';
		question: 'Which path operations make up the clip that this operation sets?';
		priority: 1;
		object: [self paintingOperation];
		view: #gtPathFor:
]

{ #category : 'testing' }
GtPdfiClippingOperation >> isClipping [
	^true
]
