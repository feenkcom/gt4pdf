"
I am a startxref keyword with the byte offset written after it, which the scanner checks against the starts of the xref sections.
"
Class {
	#name : 'GtPdfiStartxrefSegment',
	#superclass : 'GtPdfiSegment',
	#instVars : [
		'offset'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiStartxrefSegment class >> range: aRange offset: anInteger [
	^(self range: aRange) setOffset: anInteger
]

{ #category : 'testing' }
GtPdfiStartxrefSegment >> isStartxref [
	^true
]

{ #category : 'accessing' }
GtPdfiStartxrefSegment >> kindName [
	^'startxref'
]

{ #category : 'accessing' }
GtPdfiStartxrefSegment >> offset [
	^offset
]

{ #category : 'printing' }
GtPdfiStartxrefSegment >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' -> ';
		print: offset
]

{ #category : 'initialization' }
GtPdfiStartxrefSegment >> setOffset: anInteger [
	offset := anInteger
]
