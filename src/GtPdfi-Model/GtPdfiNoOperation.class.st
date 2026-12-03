"
I am an absent operation: the missing side of a deleted or inserted operation change, or the painting operation of a path building operation that no path painting operation follows. My name and key are empty, my area and effect area are GtPdfiNoArea, and my views explain the absence.
"
Class {
	#name : 'GtPdfiNoOperation',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoOperation >> area [
	^GtPdfiNoArea new
]

{ #category : 'accessing' }
GtPdfiNoOperation >> effectArea [
	^GtPdfiNoArea new
]

{ #category : 'views' }
GtPdfiNoOperation >> gtPathFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'No path painting operation follows this operation in its content source, so it belongs to no painted path.'
		on: aView
		title: 'Path'
		priority: 1)
		question: 'Why is there no path painting operation for this path?';
		yourself
]

{ #category : 'views' }
GtPdfiNoOperation >> gtRenderedFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'No operation: no path painting operation follows the path in its content source, or this is the missing side of a deleted or inserted operation, so nothing is rendered.'
		on: aView
		title: 'Rendered'
		priority: 40)
		question: 'Why does this missing operation render nothing?';
		yourself
]

{ #category : 'accessing' }
GtPdfiNoOperation >> key [
	^''
]

{ #category : 'accessing' }
GtPdfiNoOperation >> name [
	^''
]

{ #category : 'printing' }
GtPdfiNoOperation >> printOn: aStream [
	aStream nextPutAll: 'none'
]
