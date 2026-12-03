"
I am the change of an operation that has the same key in pages A and B of a content diff. My category name is empty and I am not a differing operation.
"
Class {
	#name : 'GtPdfiSameOperation',
	#superclass : 'GtPdfiOperationChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiSameOperation >> categoryName [
	"INSTRUCTIONS §14.6: same operations have no category"
	^''
]

{ #category : 'collecting' }
GtPdfiSameOperation >> differingOperations [
	^#()
]

{ #category : 'accessing' }
GtPdfiSameOperation >> kindName [
	^'same'
]
