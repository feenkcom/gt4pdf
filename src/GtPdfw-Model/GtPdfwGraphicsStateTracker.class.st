"
I track the graphics state in effect in a content stream, with a stack for q and Q.
"
Class {
	#name : 'GtPdfwGraphicsStateTracker',
	#superclass : 'Object',
	#instVars : [
		'state',
		'stack'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGraphicsStateTracker class >> initial [
	^self new setState: GtPdfwTrackedState initial
]

{ #category : 'instance creation' }
GtPdfwGraphicsStateTracker class >> unknown [
	^self new setState: GtPdfwTrackedState unknown
]

{ #category : 'accessing' }
GtPdfwGraphicsStateTracker >> depth [
	^stack size
]

{ #category : 'views' }
GtPdfwGraphicsStateTracker >> gtStateFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Graphics state';
		question: 'Which graphics state is in effect, as the writer tracks it?';
		priority: 10;
		items: [state properties , {'Saved states (q)' -> stack size printString}];
		column: 'Property'
			text: [:each | each key]
			width: 140;
		column: 'Value' text: [:each | each value]
]

{ #category : 'tracking' }
GtPdfwGraphicsStateTracker >> pop [
	state := stack removeLast
]

{ #category : 'printing' }
GtPdfwGraphicsStateTracker >> printOn: aStream [
	aStream
		nextPutAll: 'graphics state tracker, ';
		print: stack size;
		nextPutAll: ' saved'
]

{ #category : 'tracking' }
GtPdfwGraphicsStateTracker >> push [
	"PDF 32000-1 §8.4.2: q saves the graphics state"
	stack addLast: state copy
]

{ #category : 'initialization' }
GtPdfwGraphicsStateTracker >> setState: aTrackedState [
	state := aTrackedState.
	stack := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwGraphicsStateTracker >> state [
	^state
]
