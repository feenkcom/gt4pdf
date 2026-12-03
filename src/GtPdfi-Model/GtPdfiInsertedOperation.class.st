"
I am an operation of page B with no counterpart in page A, whose A side is a GtPdfiNoOperation. My category is the category noun of the operation followed by inserted, and my operator name and Rendered view come from the operation in B.
"
Class {
	#name : 'GtPdfiInsertedOperation',
	#superclass : 'GtPdfiOperationChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInsertedOperation class >> operation: anOperation [
	^self from: GtPdfiNoOperation new to: anOperation
]

{ #category : 'accessing' }
GtPdfiInsertedOperation >> categoryName [
	^operationB categoryNoun , ' inserted'
]

{ #category : 'views' }
GtPdfiInsertedOperation >> gtRenderedFor: aView [
	<gtView>
	^(aView forward)
		title: 'Rendered';
		question: 'What does the inserted operation render on page B?';
		priority: 15;
		object: [operationB];
		view: #gtRenderedFor:
]

{ #category : 'collecting' }
GtPdfiInsertedOperation >> insertedOperations [
	^{self}
]

{ #category : 'accessing' }
GtPdfiInsertedOperation >> kindName [
	^'inserted'
]

{ #category : 'accessing' }
GtPdfiInsertedOperation >> operatorName [
	^operationB name
]

{ #category : 'views' }
GtPdfiInsertedOperation >> summaryItems [
	^super summaryItems , {'Category' -> self categoryName}
]
