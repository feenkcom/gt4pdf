"
I am the absent closer of a GtPdfiBlock that is not closed before the end of its contents. I am not present and add no operations.
"
Class {
	#name : 'GtPdfiNoCloser',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoCloser >> addOperationsTo: aCollection [
]

{ #category : 'testing' }
GtPdfiNoCloser >> isPresent [
	^false
]

{ #category : 'printing' }
GtPdfiNoCloser >> printOn: aStream [
	aStream nextPutAll: 'not closed (closed at the end of the contents)'
]
