"
I count the instances and bytes of one class within a GtPdfiMemoryPart or a memory report. I can be added to, merged with another count and scaled for an estimate.
"
Class {
	#name : 'GtPdfiClassMemory',
	#superclass : 'Object',
	#instVars : [
		'className',
		'count',
		'bytes'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiClassMemory class >> className: aString [
	^self className: aString count: 0 bytes: 0
]

{ #category : 'instance creation' }
GtPdfiClassMemory class >> className: aString count: anInteger bytes: anotherInteger [
	^self new setClassName: aString count: anInteger bytes: anotherInteger
]

{ #category : 'adding' }
GtPdfiClassMemory >> add: anInteger [
	count := count + 1.
	bytes := bytes + anInteger
]

{ #category : 'adding' }
GtPdfiClassMemory >> addAll: aClassMemory [
	count := count + aClassMemory count.
	bytes := bytes + aClassMemory bytes
]

{ #category : 'accessing' }
GtPdfiClassMemory >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfiClassMemory >> className [
	^className
]

{ #category : 'accessing' }
GtPdfiClassMemory >> count [
	^count
]

{ #category : 'printing' }
GtPdfiClassMemory >> printOn: aStream [
	aStream
		nextPutAll: className;
		nextPutAll: ': ';
		print: count;
		nextPutAll: ' instances, ';
		nextPutAll: (GtPdfiMemoryReport mebibytes: bytes)
]

{ #category : 'converting' }
GtPdfiClassMemory >> scaledBy: aNumber [
	^GtPdfiClassMemory
		className: className
		count: (count * aNumber) rounded
		bytes: (bytes * aNumber) rounded
]

{ #category : 'initialization' }
GtPdfiClassMemory >> setClassName: aString count: anInteger bytes: anotherInteger [
	className := aString.
	count := anInteger.
	bytes := anotherInteger
]
