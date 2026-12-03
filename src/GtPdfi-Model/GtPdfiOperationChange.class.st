"
I am the abstract change of one content operation between pages A and B. I keep the operation on each side, a GtPdfiNoOperation on a missing side, and answer their areas and effect areas; my subclasses give the kind (same, changed, deleted, inserted) and the category name that groups differing changes.
"
Class {
	#name : 'GtPdfiOperationChange',
	#superclass : 'Object',
	#instVars : [
		'operationA',
		'operationB'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiOperationChange class >> from: anOperation to: anotherOperation [
	^self new setOperationA: anOperation operationB: anotherOperation
]

{ #category : 'areas' }
GtPdfiOperationChange >> areaInA [
	^operationA area
]

{ #category : 'areas' }
GtPdfiOperationChange >> areaInB [
	^operationB area
]

{ #category : 'accessing' }
GtPdfiOperationChange >> categoryName [
	^self subclassResponsibility
]

{ #category : 'areas' }
GtPdfiOperationChange >> changedGlyphAreaInA [
	"Only a changed text knows which of its glyphs changed; every other change shows its whole effect"
	^self effectAreaInA
]

{ #category : 'areas' }
GtPdfiOperationChange >> changedGlyphAreaInB [
	^self effectAreaInB
]

{ #category : 'collecting' }
GtPdfiOperationChange >> changedOperations [
	^#()
]

{ #category : 'collecting' }
GtPdfiOperationChange >> deletedOperations [
	^#()
]

{ #category : 'collecting' }
GtPdfiOperationChange >> differingOperations [
	^{self}
]

{ #category : 'accessing' }
GtPdfiOperationChange >> effectAreaInA [
	^operationA effectArea
]

{ #category : 'accessing' }
GtPdfiOperationChange >> effectAreaInB [
	^operationB effectArea
]

{ #category : 'views' }
GtPdfiOperationChange >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self summaryItems]
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'What kind of change is this, and which operations, keys and areas does it compare?';
		yourself
]

{ #category : 'testing' }
GtPdfiOperationChange >> hasChangedGlyphs [
	^false
]

{ #category : 'collecting' }
GtPdfiOperationChange >> insertedOperations [
	^#()
]

{ #category : 'accessing' }
GtPdfiOperationChange >> kindName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiOperationChange >> operationA [
	^operationA
]

{ #category : 'accessing' }
GtPdfiOperationChange >> operationB [
	^operationB
]

{ #category : 'accessing' }
GtPdfiOperationChange >> operatorName [
	^operationA name
]

{ #category : 'printing' }
GtPdfiOperationChange >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		space;
		print: operationA;
		nextPutAll: ' -> ';
		print: operationB
]

{ #category : 'initialization' }
GtPdfiOperationChange >> setOperationA: anOperation operationB: anotherOperation [
	operationA := anOperation.
	operationB := anotherOperation
]

{ #category : 'views' }
GtPdfiOperationChange >> summaryItems [
	^
	{'Change' -> self kindName.
	'A' -> operationA.
	'B' -> operationB.
	'Key in A' -> operationA key.
	'Key in B' -> operationB key.
	'Area in A' -> self areaInA.
	'Area in B' -> self areaInB}
]

{ #category : 'printing' }
GtPdfiOperationChange >> textChangeDescriptions [
	^#()
]
