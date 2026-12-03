"
I am the absent byte range of a value, object or finding that has no bytes of its own in the file, such as a value built in memory or read from a backend dump. I have size 0 and empty bytes, include no offset, and answer an empty file as source.
"
Class {
	#name : 'GtPdfiNoRange',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoRange >> bytes [
	^ByteArray new
]

{ #category : 'views' }
GtPdfiNoRange >> gtSourceFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'This object has no byte range: it comes from the backend only, or it has no bytes of its own.'
		on: aView
		title: 'Source'
		priority: 10)
		question: 'Why does this object have no byte range?';
		yourself
]

{ #category : 'testing' }
GtPdfiNoRange >> hasRange [
	^false
]

{ #category : 'printing' }
GtPdfiNoRange >> printOn: aStream [
	aStream nextPutAll: 'no range'
]

{ #category : 'accessing' }
GtPdfiNoRange >> size [
	^0
]

{ #category : 'printing' }
GtPdfiNoRange >> sizeDescription [
	^''
]

{ #category : 'accessing' }
GtPdfiNoRange >> source [
	^GtPdfiFile bytes: #[] name: 'no source'
]
