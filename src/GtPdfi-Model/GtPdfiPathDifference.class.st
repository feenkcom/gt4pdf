"
I am one difference reported by the object diff: a path from the trailer, made of /Key steps, zero-based [index] steps and a #stream suffix, and the GtPdfiValueChange found there.
"
Class {
	#name : 'GtPdfiPathDifference',
	#superclass : 'Object',
	#instVars : [
		'path',
		'change'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPathDifference class >> path: aString change: aValueChange [
	^self new setPath: aString change: aValueChange
]

{ #category : 'accessing' }
GtPdfiPathDifference >> change [
	^change
]

{ #category : 'views' }
GtPdfiPathDifference >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [{'Path' -> path} , change summaryItems]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What changed at this object path?';
		yourself
]

{ #category : 'accessing' }
GtPdfiPathDifference >> path [
	^path
]

{ #category : 'printing' }
GtPdfiPathDifference >> printOn: aStream [
	aStream
		nextPutAll: path;
		nextPutAll: ': ';
		print: change
]

{ #category : 'initialization' }
GtPdfiPathDifference >> setPath: aString change: aValueChange [
	path := aString.
	change := aValueChange
]
