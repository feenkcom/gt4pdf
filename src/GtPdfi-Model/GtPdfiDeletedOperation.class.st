"
I am an operation of page A with no counterpart in page B, whose B side is a GtPdfiNoOperation. My category is the category noun of the operation followed by deleted, and my Rendered view shows the operation in A.
"
Class {
	#name : 'GtPdfiDeletedOperation',
	#superclass : 'GtPdfiOperationChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDeletedOperation class >> operation: anOperation [
	^self from: anOperation to: GtPdfiNoOperation new
]

{ #category : 'accessing' }
GtPdfiDeletedOperation >> categoryName [
	^operationA categoryNoun , ' deleted'
]

{ #category : 'collecting' }
GtPdfiDeletedOperation >> deletedOperations [
	^{self}
]

{ #category : 'views' }
GtPdfiDeletedOperation >> gtRenderedFor: aView [
	<gtView>
	^(aView forward)
		title: 'Rendered';
		question: 'What did the deleted operation render on page A?';
		priority: 15;
		object: [operationA];
		view: #gtRenderedFor:
]

{ #category : 'accessing' }
GtPdfiDeletedOperation >> kindName [
	^'deleted'
]

{ #category : 'views' }
GtPdfiDeletedOperation >> summaryItems [
	^super summaryItems , {'Category' -> self categoryName}
]
