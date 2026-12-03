"
I stand for a null JSON value of an optional field in a backend dump, such as an event label or an annotation type, answered by GtPdfiDumpReader instead of nil. I print as null, have size 0 and equal every other GtPdfiNoData.
"
Class {
	#name : 'GtPdfiNoData',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'comparing' }
GtPdfiNoData >> = anObject [
	^self class = anObject class
]

{ #category : 'comparing' }
GtPdfiNoData >> hash [
	^self class hash
]

{ #category : 'printing' }
GtPdfiNoData >> printOn: aStream [
	aStream nextPutAll: 'null'
]

{ #category : 'accessing' }
GtPdfiNoData >> size [
	^0
]
