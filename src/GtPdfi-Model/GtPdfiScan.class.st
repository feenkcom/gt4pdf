"
I am the result of GtPdfiScanner on a file: the header version, the segments in file order, the revisions, the object table of the scanned objects and the findings. I answer whether the file is linearized or encrypted.
"
Class {
	#name : 'GtPdfiScan',
	#superclass : 'Object',
	#instVars : [
		'file',
		'version',
		'segments',
		'revisions',
		'table',
		'findings'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiScan class >> file: aFile version: aVersion [
	^self new setFile: aFile version: aVersion
]

{ #category : 'building' }
GtPdfiScan >> addFinding: aFinding [
	^findings add: aFinding
]

{ #category : 'building' }
GtPdfiScan >> addRevision: aRevision [
	^revisions add: aRevision
]

{ #category : 'building' }
GtPdfiScan >> addSegment: aSegment [
	^segments add: aSegment
]

{ #category : 'accessing' }
GtPdfiScan >> file [
	^file
]

{ #category : 'accessing' }
GtPdfiScan >> findings [
	^findings
]

{ #category : 'querying' }
GtPdfiScan >> findingsOfClass: aClass [
	^findings select: [:each | each class = aClass]
]

{ #category : 'views' }
GtPdfiScan >> gtFindingsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		findings: [findings]
		on: aView
		priority: 40)
		question: 'Which problems did the byte scan find in this file?';
		yourself
]

{ #category : 'views' }
GtPdfiScan >> gtRevisionsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		revisions: [revisions]
		on: aView
		priority: 15)
		question: 'Which revisions does this file have, with their ranges, xref sections and trailers?';
		yourself
]

{ #category : 'views' }
GtPdfiScan >> gtSegmentsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		segments: [segments]
		of: self
		on: aView
		title: 'Segments'
		priority: 10)
		question: 'Which segments make up this file, in file order, and to which revision does each belong?';
		yourself
]

{ #category : 'views' }
GtPdfiScan >> gtTrailerFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Trailer';
		question: 'Which trailers does this file have, and to which revision does each belong?';
		priority: 30;
		items: [self trailers];
		column: 'Range'
			text: [:each | each range printString]
			width: 110;
		column: 'Revision'
			text: 
				[:each |
				(revisions
					detect: [:revision | revision trailer dictionary == each dictionary]
					ifNone: [GtPdfiNoRevision new]) label]
			width: 70;
		column: 'Dictionary' text: [:each | each dictionary shortDescription]
]

{ #category : 'views' }
GtPdfiScan >> gtXrefFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		xrefSections: [self xrefSections]
		on: aView
		priority: 20)
		question: 'Which xref sections does this file have, and are their entries consistent?';
		yourself
]

{ #category : 'querying' }
GtPdfiScan >> hasEncryption [
	^self trailers
		anySatisfy: [:each | each dictionary includesKey: 'Encrypt']
]

{ #category : 'querying' }
GtPdfiScan >> isLinearized [
	"ISO 32000-1 Annex F, §6 rule 8: the first object of a linearized file is its linearization parameter dictionary"
	| objectSegments |
	objectSegments := self objectSegments.
	^objectSegments notEmpty
		and: [objectSegments first object value includesKey: 'Linearized']
]

{ #category : 'querying' }
GtPdfiScan >> isXrefSectionStartAt: anOffset [
	^segments anySatisfy: [:each | each startsXrefSectionAt: anOffset]
]

{ #category : 'querying' }
GtPdfiScan >> lastTrailer [
	^revisions isEmpty
		ifTrue: [GtPdfiNoTrailer new]
		ifFalse: [revisions last trailer]
]

{ #category : 'querying' }
GtPdfiScan >> objectSegmentAt: anOffset [
	^segments
		detect: [:each | each isObjectSegment and: [each range start = anOffset]]
		ifNone: [GtPdfiNoTarget new]
]

{ #category : 'querying' }
GtPdfiScan >> objectSegments [
	^segments select: [:each | each isObjectSegment]
]

{ #category : 'querying' }
GtPdfiScan >> objectStreamNumbered: aNumber [
	^(segments select: [:each | each isObjectStreamNumbered: aNumber])
		ifEmpty: [GtPdfiNoTarget new]
		ifNotEmpty: [:found | found last]
]

{ #category : 'querying' }
GtPdfiScan >> objects [
	^segments flatCollect: [:each | each objects]
]

{ #category : 'printing' }
GtPdfiScan >> printOn: aStream [
	aStream
		nextPutAll: 'scan of ';
		nextPutAll: file name;
		nextPutAll: ' (';
		print: segments size;
		nextPutAll: ' segments, ';
		print: revisions size;
		nextPutAll: ' revisions)'
]

{ #category : 'querying' }
GtPdfiScan >> revisionOf: aSegment [
	^revisions detect: [:each | each includesSegment: aSegment]
		ifNone: [GtPdfiNoRevision new]
]

{ #category : 'accessing' }
GtPdfiScan >> revisions [
	^revisions
]

{ #category : 'accessing' }
GtPdfiScan >> segments [
	^segments
]

{ #category : 'initialization' }
GtPdfiScan >> setFile: aFile version: aVersion [
	file := aFile.
	version := aVersion.
	segments := OrderedCollection new.
	revisions := OrderedCollection new.
	table := GtPdfiObjectTable new.
	findings := OrderedCollection new
]

{ #category : 'querying' }
GtPdfiScan >> startxrefSegments [
	^segments select: [:each | each isStartxref]
]

{ #category : 'accessing' }
GtPdfiScan >> table [
	^table
]

{ #category : 'querying' }
GtPdfiScan >> trailers [
	^segments flatCollect: [:each | each trailers]
]

{ #category : 'building' }
GtPdfiScan >> truncateFindingsTo: aCount [
	[findings size > aCount] whileTrue: [findings removeLast]
]

{ #category : 'building' }
GtPdfiScan >> truncateSegmentsTo: aCount [
	[segments size > aCount] whileTrue: [segments removeLast]
]

{ #category : 'accessing' }
GtPdfiScan >> version [
	^version
]

{ #category : 'querying' }
GtPdfiScan >> xrefSections [
	^segments flatCollect: [:each | each xrefSections]
]
