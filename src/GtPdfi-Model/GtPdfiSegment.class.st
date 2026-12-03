"
I am the abstract root of the segments: consecutive byte ranges into which GtPdfiScanner splits a file. My subclasses are the header, whitespace and comments, objects, xref tables, trailers, startxref, %%EOF and unrecognized bytes; by default I contain no objects, xref sections or trailers.
"
Class {
	#name : 'GtPdfiSegment',
	#superclass : 'Object',
	#instVars : [
		'range'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiSegment class >> range: aRange [
	^self new setRange: aRange
]

{ #category : 'views' }
GtPdfiSegment >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Which bytes of the file make up this segment?';
		priority: 10;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'testing' }
GtPdfiSegment >> isEof [
	^false
]

{ #category : 'testing' }
GtPdfiSegment >> isObjectSegment [
	^false
]

{ #category : 'testing' }
GtPdfiSegment >> isObjectStreamNumbered: aNumber [
	^false
]

{ #category : 'testing' }
GtPdfiSegment >> isStartxref [
	^false
]

{ #category : 'testing' }
GtPdfiSegment >> isTrailerSegment [
	^false
]

{ #category : 'accessing' }
GtPdfiSegment >> kindName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiSegment >> label [
	^self kindName
]

{ #category : 'testing' }
GtPdfiSegment >> matchesNumber: aNumber generation: aGeneration [
	^false
]

{ #category : 'accessing' }
GtPdfiSegment >> objects [
	^#()
]

{ #category : 'printing' }
GtPdfiSegment >> printOn: aStream [
	aStream
		nextPutAll: self kindName;
		space;
		print: range
]

{ #category : 'accessing' }
GtPdfiSegment >> range [
	^range
]

{ #category : 'initialization' }
GtPdfiSegment >> setRange: aRange [
	range := aRange
]

{ #category : 'testing' }
GtPdfiSegment >> startsXrefSectionAt: anOffset [
	^false
]

{ #category : 'accessing' }
GtPdfiSegment >> trailers [
	^#()
]

{ #category : 'accessing' }
GtPdfiSegment >> xrefSections [
	^#()
]
