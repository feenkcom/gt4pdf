"
I am the abstract change of one value found by the object diff at a path, kept in a GtPdfiPathDifference. My subclasses say whether the value was added in B, removed from A or changed, and answer the kind name and the descriptions before and after.
"
Class {
	#name : 'GtPdfiValueChange',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiValueChange >> afterDescription [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiValueChange >> beforeDescription [
	^self subclassResponsibility
]

{ #category : 'views' }
GtPdfiValueChange >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self summaryItems]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What kind of value change is this, and which values does it compare?';
		yourself
]

{ #category : 'accessing' }
GtPdfiValueChange >> kindName [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiValueChange >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		space;
		nextPutAll: self beforeDescription;
		nextPutAll: ' -> ';
		nextPutAll: self afterDescription
]

{ #category : 'accessing' }
GtPdfiValueChange >> summary [
	^self kindName
]

{ #category : 'views' }
GtPdfiValueChange >> summaryItems [
	^self subclassResponsibility
]
