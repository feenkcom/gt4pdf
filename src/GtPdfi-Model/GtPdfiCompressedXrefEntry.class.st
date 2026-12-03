"
I am a type 2 entry of a cross-reference stream: the object of my number is stored in an object stream at an index, with generation 0. I am consistent when the member at that index of the scanned object stream has my number.
"
Class {
	#name : 'GtPdfiCompressedXrefEntry',
	#superclass : 'GtPdfiXrefEntry',
	#instVars : [
		'streamNumber',
		'index'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiCompressedXrefEntry class >> scan: aScan number: aNumber streamNumber: aStreamNumber index: anIndex range: aRange [
	^(self new
		setScan: aScan
		number: aNumber
		generation: 0
		range: aRange) setStreamNumber: aStreamNumber index: anIndex
]

{ #category : 'accessing' }
GtPdfiCompressedXrefEntry >> declaredDescription [
	^'in object stream ' , streamNumber printString , ' index '
		, index printString
]

{ #category : 'accessing' }
GtPdfiCompressedXrefEntry >> driftDescription [
	^self isConsistent
		ifTrue: ['']
		ifFalse: 
			['object stream ' , streamNumber printString , ' has no object '
				, number printString , ' at index '
				, index printString]
]

{ #category : 'accessing' }
GtPdfiCompressedXrefEntry >> index [
	^index
]

{ #category : 'testing' }
GtPdfiCompressedXrefEntry >> isConsistent [
	^((scan objectStreamNumbered: streamNumber) memberAtIndex: index
		ifAbsent: [^false]) number
		= number
]

{ #category : 'accessing' }
GtPdfiCompressedXrefEntry >> kindName [
	^'compressed'
]

{ #category : 'initialization' }
GtPdfiCompressedXrefEntry >> setStreamNumber: aStreamNumber index: anIndex [
	streamNumber := aStreamNumber.
	index := anIndex
]

{ #category : 'accessing' }
GtPdfiCompressedXrefEntry >> streamNumber [
	^streamNumber
]

{ #category : 'accessing' }
GtPdfiCompressedXrefEntry >> target [
	^(scan objectStreamNumbered: streamNumber) memberAtIndex: index
		ifAbsent: [GtPdfiNoTarget new]
]
