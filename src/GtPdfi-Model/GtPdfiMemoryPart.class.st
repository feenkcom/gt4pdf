"
I am one named part of a memory report, with a source label, the number of objects, their bytes and a GtPdfiClassMemory per class. I can absorb another part, be prefixed with a name and be scaled for an estimate.
"
Class {
	#name : 'GtPdfiMemoryPart',
	#superclass : 'Object',
	#instVars : [
		'name',
		'source',
		'objects',
		'bytes',
		'classes'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMemoryPart class >> name: aString source: anotherString [
	^self
		name: aString
		source: anotherString
		objects: 0
		bytes: 0
		classes: Dictionary new
]

{ #category : 'instance creation' }
GtPdfiMemoryPart class >> name: aString source: anotherString objects: anInteger bytes: anotherInteger classes: aDictionary [
	^self new
		setName: aString
		source: anotherString
		objects: anInteger
		bytes: anotherInteger
		classes: aDictionary
]

{ #category : 'adding' }
GtPdfiMemoryPart >> add: anObject [
	| size |
	size := anObject sizeInMemory.
	objects := objects + 1.
	bytes := bytes + size.
	(classes at: anObject class name
		ifAbsentPut: [GtPdfiClassMemory className: anObject class name]) add: size
]

{ #category : 'adding' }
GtPdfiMemoryPart >> addClassesTo: aDictionary [
	classes keysAndValuesDo: 
			[:key :value |
			(aDictionary at: key ifAbsentPut: [GtPdfiClassMemory className: key])
				addAll: value]
]

{ #category : 'adding' }
GtPdfiMemoryPart >> addPart: aMemoryPart [
	objects := objects + aMemoryPart objects.
	bytes := bytes + aMemoryPart bytes.
	aMemoryPart addClassesTo: classes
]

{ #category : 'accessing' }
GtPdfiMemoryPart >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfiMemoryPart >> classes [
	^(classes values asSortedCollection: [:a :b | a bytes >= b bytes]) asArray
]

{ #category : 'views' }
GtPdfiMemoryPart >> gtClassesFor: aView [
	<gtView>
	^(GtPdfiMemoryReport
		classes: [self classes]
		of: bytes
		on: aView)
		question: 'Which classes take the most memory in this part?';
		yourself
]

{ #category : 'accessing' }
GtPdfiMemoryPart >> name [
	^name
]

{ #category : 'accessing' }
GtPdfiMemoryPart >> objects [
	^objects
]

{ #category : 'converting' }
GtPdfiMemoryPart >> prefixed: aString [
	^GtPdfiMemoryPart
		name: aString , name
		source: source
		objects: objects
		bytes: bytes
		classes: classes copy
]

{ #category : 'printing' }
GtPdfiMemoryPart >> printOn: aStream [
	aStream
		nextPutAll: name;
		nextPutAll: ': ';
		print: objects;
		nextPutAll: ' objects, ';
		nextPutAll: (GtPdfiMemoryReport mebibytes: bytes)
]

{ #category : 'converting' }
GtPdfiMemoryPart >> scaledBy: aNumber [
	"INSTRUCTIONS §7.9: a page part of an estimate is its sampled pages scaled by total weight / sampled weight"
	| scaled |
	scaled := Dictionary new.
	classes
		keysAndValuesDo: [:key :value | scaled at: key put: (value scaledBy: aNumber)].
	^GtPdfiMemoryPart
		name: name
		source: source
		objects: (objects * aNumber) rounded
		bytes: (bytes * aNumber) rounded
		classes: scaled
]

{ #category : 'initialization' }
GtPdfiMemoryPart >> setName: aString source: anotherString objects: anInteger bytes: anotherInteger classes: aDictionary [
	name := aString.
	source := anotherString.
	objects := anInteger.
	bytes := anotherInteger.
	classes := aDictionary
]

{ #category : 'accessing' }
GtPdfiMemoryPart >> source [
	^source
]
