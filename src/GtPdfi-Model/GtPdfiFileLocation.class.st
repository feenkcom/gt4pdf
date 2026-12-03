"
I am the location of an indirect object written directly in the file: the byte offset where its header starts.
"
Class {
	#name : 'GtPdfiFileLocation',
	#superclass : 'Object',
	#instVars : [
		'offset'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFileLocation class >> offset: anInteger [
	^self new setOffset: anInteger
]

{ #category : 'accessing' }
GtPdfiFileLocation >> offset [
	^offset
]

{ #category : 'printing' }
GtPdfiFileLocation >> printOn: aStream [
	aStream
		nextPutAll: 'file offset ';
		print: offset
]

{ #category : 'initialization' }
GtPdfiFileLocation >> setOffset: anInteger [
	offset := anInteger
]
