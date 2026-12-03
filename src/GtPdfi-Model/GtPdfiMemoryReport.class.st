"
I am the abstract report of the memory used by a document, a page or a document diff, split into GtPdfiMemoryPart. I answer totals, parts grouped by source and the merged per-class sizes. GtPdfiMemoryMeasurement counts every object, GtPdfiMemoryEstimate scales sampled pages.
"
Class {
	#name : 'GtPdfiMemoryReport',
	#superclass : 'Object',
	#instVars : [
		'subject',
		'parts'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'views' }
GtPdfiMemoryReport class >> classes: aBlock of: aTotal on: aView [
	^(aView columnedList)
		title: 'Classes';
		priority: 30;
		items: aBlock;
		column: 'Class'
			text: [:each | each className]
			width: 280;
		column: 'Instances'
			text: [:each | each count printString]
			width: 100;
		column: 'Size'
			text: [:each | self mebibytes: each bytes]
			width: 100;
		column: 'Share' text: [:each | self percentOf: each bytes in: aTotal]
]

{ #category : 'printing' }
GtPdfiMemoryReport class >> mebibytes: anInteger [
	^anInteger < 1048576
		ifTrue: [(anInteger / 1024 printShowingDecimalPlaces: 1) , ' KiB']
		ifFalse: [(anInteger / 1048576 printShowingDecimalPlaces: 1) , ' MiB']
]

{ #category : 'printing' }
GtPdfiMemoryReport class >> percentOf: anInteger in: aTotal [
	^aTotal = 0
		ifTrue: ['0.0 %']
		ifFalse: [(anInteger * 100 / aTotal printShowingDecimalPlaces: 1) , ' %']
]

{ #category : 'instance creation' }
GtPdfiMemoryReport class >> subject: anObject parts: someParts [
	^self new setSubject: anObject parts: someParts
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> classes [
	| merged |
	merged := Dictionary new.
	parts do: [:each | each addClassesTo: merged].
	^(merged values asSortedCollection: [:a :b | a bytes >= b bytes]) asArray
]

{ #category : 'views' }
GtPdfiMemoryReport >> gtClassesFor: aView [
	<gtView>
	^(self class
		classes: [self classes]
		of: self totalBytes
		on: aView)
		question: 'Which classes take the most memory over all parts of this report?';
		yourself
]

{ #category : 'views' }
GtPdfiMemoryReport >> gtPartsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Parts';
		question: 'How many objects and bytes does each part take, and what share of the total is it?';
		priority: 10;
		items: [parts];
		column: 'Part'
			text: [:each | each name]
			width: 200;
		column: 'Source'
			text: [:each | each source]
			width: 140;
		column: 'Objects'
			text: [:each | each objects printString]
			width: 100;
		column: 'Size'
			text: [:each | self class mebibytes: each bytes]
			width: 100;
		column: 'Share'
			text: [:each | self class percentOf: each bytes in: self totalBytes]
]

{ #category : 'views' }
GtPdfiMemoryReport >> gtSourcesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'By source';
		question: 'How much memory comes from each source, such as PNG rasters, mutool glyphs, other mutool data and the object model?';
		priority: 20;
		items: [self sources];
		column: 'Source'
			text: [:each | each source]
			width: 200;
		column: 'Objects'
			text: [:each | each objects printString]
			width: 100;
		column: 'Size'
			text: [:each | self class mebibytes: each bytes]
			width: 100;
		column: 'Share'
			text: [:each | self class percentOf: each bytes in: self totalBytes]
]

{ #category : 'views' }
GtPdfiMemoryReport >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self summaryItems]
		on: aView
		title: 'Summary'
		priority: 5)
		question: 'How many objects and bytes does this memory report count in total, and for which object?';
		yourself
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> kindName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> partNamed: aString [
	^parts detect: [:each | each name = aString]
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> parts [
	^parts
]

{ #category : 'printing' }
GtPdfiMemoryReport >> printOn: aStream [
	aStream
		nextPutAll: 'memory ';
		nextPutAll: self kindName;
		nextPutAll: ': ';
		print: self totalObjects;
		nextPutAll: ' objects, ';
		nextPutAll: (self class mebibytes: self totalBytes)
]

{ #category : 'initialization' }
GtPdfiMemoryReport >> setSubject: anObject parts: someParts [
	subject := anObject.
	parts := someParts asArray
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> sources [
	"INSTRUCTIONS §7.9: PNG rasters, mutool glyphs, other mutool data, object model (and diff)"
	| bySource |
	bySource := Dictionary new.
	parts do: 
			[:each |
			(bySource at: each source
				ifAbsentPut: [GtPdfiMemoryPart name: each source source: each source])
					addPart: each].
	^(bySource values asSortedCollection: [:a :b | a bytes >= b bytes])
		asArray
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> subject [
	^subject
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> summaryItems [
	^
	{'Kind' -> self kindName.
	'Of' -> subject.
	'Objects' -> self totalObjects.
	'Size' -> (self class mebibytes: self totalBytes).
	'Bytes' -> self totalBytes}
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> totalBytes [
	^parts inject: 0 into: [:sum :each | sum + each bytes]
]

{ #category : 'accessing' }
GtPdfiMemoryReport >> totalObjects [
	^parts inject: 0 into: [:sum :each | sum + each objects]
]
