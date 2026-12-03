"
I am the header of a file: the %PDF-x.y line and the comment lines right after it, with the version read from the header.
"
Class {
	#name : 'GtPdfiHeaderSegment',
	#superclass : 'GtPdfiSegment',
	#instVars : [
		'version'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiHeaderSegment class >> range: aRange version: aVersion [
	^(self range: aRange) setVersion: aVersion
]

{ #category : 'accessing' }
GtPdfiHeaderSegment >> kindName [
	^'header'
]

{ #category : 'initialization' }
GtPdfiHeaderSegment >> setVersion: aVersion [
	version := aVersion
]

{ #category : 'accessing' }
GtPdfiHeaderSegment >> version [
	^version
]
