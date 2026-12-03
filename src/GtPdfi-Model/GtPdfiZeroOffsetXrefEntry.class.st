"
I am an in-use row of an xref table or xref stream that declares offset 0, where no object can start. I count as free, so the object number is removed from the scanned object table when I am its latest entry, and the scanner reports me with a GtPdfiZeroOffsetXrefEntryFinding.
"
Class {
	#name : 'GtPdfiZeroOffsetXrefEntry',
	#superclass : 'GtPdfiXrefEntry',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiZeroOffsetXrefEntry class >> scan: aScan number: aNumber generation: aGeneration range: aRange [
	^self new
		setScan: aScan
		number: aNumber
		generation: aGeneration
		range: aRange
]

{ #category : 'accessing' }
GtPdfiZeroOffsetXrefEntry >> declaredDescription [
	^'@0 (a deleted object)'
]

{ #category : 'testing' }
GtPdfiZeroOffsetXrefEntry >> isFree [
	"INSTRUCTIONS §6 rule 9: no object starts at offset 0; iText 2 writes deleted objects so"
	^true
]

{ #category : 'testing' }
GtPdfiZeroOffsetXrefEntry >> isZeroOffset [
	^true
]

{ #category : 'accessing' }
GtPdfiZeroOffsetXrefEntry >> kindName [
	^'in use at offset 0'
]
