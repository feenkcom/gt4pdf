"
I am one revision of a scanned file: the segments from the end of the previous revision up to and including a %%EOF marker; the first revision of a linearized file runs to its second marker. I answer my trailer, startxref, %%EOF and xref sections, and the findings about my segments.
"
Class {
	#name : 'GtPdfiRevision',
	#superclass : 'Object',
	#instVars : [
		'scan',
		'index',
		'segments'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiRevision class >> scan: aScan index: anInteger [
	^self new setScan: aScan index: anInteger
]

{ #category : 'building' }
GtPdfiRevision >> addSegment: aSegment [
	^segments add: aSegment
]

{ #category : 'accessing' }
GtPdfiRevision >> documentTrailerAmong: aCollection [
	"ISO 32000-1 Annex F: in the first revision of a linearized file the first-page trailer holds the document trailer's entries; the main trailer has only /Size"
	^(index = 1 and: [scan isLinearized])
		ifTrue: [aCollection first]
		ifFalse: [aCollection last]
]

{ #category : 'accessing' }
GtPdfiRevision >> eof [
	^(segments select: [:each | each isEof]) ifEmpty: [GtPdfiNoEof new]
		ifNotEmpty: [:found | found last]
]

{ #category : 'accessing' }
GtPdfiRevision >> findings [
	| subjects |
	subjects := IdentitySet new.
	subjects
		add: self;
		addAll: segments;
		addAll: self objects;
		addAll: (segments flatCollect: [:each | each trailers]).
	self xrefSections do: 
			[:each |
			subjects
				add: each;
				addAll: each entries].
	^scan findings select: [:each | subjects includes: each subject]
]

{ #category : 'views' }
GtPdfiRevision >> gtFindingsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		findings: [self findings]
		on: aView
		priority: 40)
		question: 'Which findings are about the segments of this revision?';
		yourself
]

{ #category : 'views' }
GtPdfiRevision >> gtSegmentsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		segments: [segments]
		of: scan
		on: aView
		title: 'Segments'
		priority: 10)
		question: 'Which segments make up this revision, in file order?';
		yourself
]

{ #category : 'views' }
GtPdfiRevision >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Index' -> index.
			'Range' -> self range.
			'Objects' -> self objects size.
			'Xref sections' -> self xrefSections.
			'Trailer' -> self trailer.
			'startxref' -> self startxref.
			'%%EOF' -> self eof}]
		on: aView
		title: 'Summary'
		priority: 5)
		question: 'What does this revision consist of: its range, object count, xref sections, trailer, startxref and EOF marker?';
		yourself
]

{ #category : 'views' }
GtPdfiRevision >> gtTrailerFor: aView [
	<gtView>
	^(aView forward)
		title: 'Trailer';
		question: 'What does the trailer of this revision contain?';
		priority: 30;
		object: [self trailer dictionary];
		view: #gtValueTreeFor:
]

{ #category : 'views' }
GtPdfiRevision >> gtXrefFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		xrefSections: [self xrefSections]
		on: aView
		priority: 20)
		question: 'Which xref sections does this revision have, and are their entries consistent?';
		yourself
]

{ #category : 'testing' }
GtPdfiRevision >> includesSegment: aSegment [
	^segments includes: aSegment
]

{ #category : 'accessing' }
GtPdfiRevision >> index [
	^index
]

{ #category : 'building' }
GtPdfiRevision >> isRevision [
	^true
]

{ #category : 'printing' }
GtPdfiRevision >> label [
	^index printString
]

{ #category : 'accessing' }
GtPdfiRevision >> objects [
	^segments flatCollect: [:each | each objects]
]

{ #category : 'printing' }
GtPdfiRevision >> printOn: aStream [
	aStream
		nextPutAll: 'revision ';
		print: index
]

{ #category : 'accessing' }
GtPdfiRevision >> range [
	^segments isEmpty
		ifTrue: 
			[GtPdfiByteRange
				source: scan file
				start: 0
				stop: 0]
		ifFalse: 
			[GtPdfiByteRange
				source: scan file
				start: segments first range start
				stop: segments last range stop]
]

{ #category : 'accessing' }
GtPdfiRevision >> scan [
	^scan
]

{ #category : 'accessing' }
GtPdfiRevision >> segments [
	^segments
]

{ #category : 'initialization' }
GtPdfiRevision >> setScan: aScan index: anInteger [
	scan := aScan.
	index := anInteger.
	segments := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfiRevision >> startxref [
	^(segments select: [:each | each isStartxref])
		ifEmpty: [GtPdfiNoStartxref new]
		ifNotEmpty: [:found | found last]
]

{ #category : 'accessing' }
GtPdfiRevision >> trailer [
	| trailers |
	trailers := (segments select: [:each | each isTrailerSegment])
				collect: [:each | each trailer].
	trailers isEmpty
		ifTrue: [trailers := segments flatCollect: [:each | each trailers]].
	^trailers isEmpty
		ifTrue: [GtPdfiNoTrailer new]
		ifFalse: [self documentTrailerAmong: trailers]
]

{ #category : 'accessing' }
GtPdfiRevision >> xrefSections [
	"Tables before streams, so that the /XRefStm stream of a hybrid file overrides the free rows of its table"
	| sections |
	sections := (segments flatCollect: [:each | each xrefSections])
				asOrderedCollection.
	self xrefStreamSectionsOfTrailers
		do: [:each | (sections includes: each) ifFalse: [sections add: each]].
	^(sections select: [:each | each isTable])
		, (sections reject: [:each | each isTable])
]

{ #category : 'accessing' }
GtPdfiRevision >> xrefStreamSectionsOfTrailers [
	^(segments select: [:each | each isTrailerSegment]) flatCollect: 
			[:each |
			(scan
				objectSegmentAt: ((each trailer dictionary at: 'XRefStm') integerOr: -1))
					xrefSections]
]
