"
I am the location of an indirect object stored in an object stream: the number of that stream and the index of the object in it.
"
Class {
	#name : 'GtPdfiObjectStreamLocation',
	#superclass : 'Object',
	#instVars : [
		'streamNumber',
		'index'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiObjectStreamLocation class >> streamNumber: aNumber index: anIndex [
	^self new setStreamNumber: aNumber index: anIndex
]

{ #category : 'accessing' }
GtPdfiObjectStreamLocation >> index [
	^index
]

{ #category : 'printing' }
GtPdfiObjectStreamLocation >> printOn: aStream [
	aStream
		nextPutAll: 'object stream ';
		print: streamNumber;
		nextPutAll: ', index ';
		print: index
]

{ #category : 'initialization' }
GtPdfiObjectStreamLocation >> setStreamNumber: aNumber index: anIndex [
	streamNumber := aNumber.
	index := anIndex
]

{ #category : 'accessing' }
GtPdfiObjectStreamLocation >> streamNumber [
	^streamNumber
]
