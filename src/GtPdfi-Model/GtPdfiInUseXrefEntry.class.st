"
I am an in-use cross-reference entry, an n row of an xref table or a type 1 row of an xref stream, declaring the byte offset of an object. I am consistent when an object of my number and generation starts there; otherwise my drift description says where such objects start, or that the file has none.
"
Class {
	#name : 'GtPdfiInUseXrefEntry',
	#superclass : 'GtPdfiXrefEntry',
	#instVars : [
		'offset'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiInUseXrefEntry class >> scan: aScan number: aNumber generation: aGeneration offset: anOffset range: aRange [
	^(self new
		setScan: aScan
		number: aNumber
		generation: aGeneration
		range: aRange) setOffset: anOffset
]

{ #category : 'accessing' }
GtPdfiInUseXrefEntry >> declaredDescription [
	^'@' , offset printString
]

{ #category : 'accessing' }
GtPdfiInUseXrefEntry >> driftDescription [
	| offsets |
	self isConsistent ifTrue: [^''].
	offsets := self objectSegmentOffsets.
	^offsets isEmpty
		ifTrue: 
			['no object ' , number printString , ' ' , generation printString
				, ' in the file']
		ifFalse: 
			['object ' , number printString , ' ' , generation printString
				, ' starts at '
					, (', ' join: (offsets collect: [:each | each printString])) , ' (drift '
				, (offset - offsets last) printString , ')']
]

{ #category : 'testing' }
GtPdfiInUseXrefEntry >> isConsistent [
	^self target matchesNumber: number generation: generation
]

{ #category : 'accessing' }
GtPdfiInUseXrefEntry >> kindName [
	^'in use'
]

{ #category : 'accessing' }
GtPdfiInUseXrefEntry >> objectSegmentOffsets [
	^(scan objectSegments
		select: [:each | each matchesNumber: number generation: generation])
			collect: [:each | each range start]
]

{ #category : 'accessing' }
GtPdfiInUseXrefEntry >> offset [
	^offset
]

{ #category : 'initialization' }
GtPdfiInUseXrefEntry >> setOffset: anOffset [
	offset := anOffset
]

{ #category : 'accessing' }
GtPdfiInUseXrefEntry >> target [
	^scan objectSegmentAt: offset
]
