"
I am a free cross-reference entry, an f row of an xref table or a type 0 row of an xref stream, holding the next free object number. When I am the latest entry of a number, the scanner removes that number from the object table.
"
Class {
	#name : 'GtPdfiFreeXrefEntry',
	#superclass : 'GtPdfiXrefEntry',
	#instVars : [
		'nextFree'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFreeXrefEntry class >> scan: aScan number: aNumber generation: aGeneration nextFree: aNextFree range: aRange [
	^(self new
		setScan: aScan
		number: aNumber
		generation: aGeneration
		range: aRange) setNextFree: aNextFree
]

{ #category : 'accessing' }
GtPdfiFreeXrefEntry >> declaredDescription [
	^'next free ' , nextFree printString
]

{ #category : 'testing' }
GtPdfiFreeXrefEntry >> isFree [
	^true
]

{ #category : 'accessing' }
GtPdfiFreeXrefEntry >> kindName [
	^'free'
]

{ #category : 'accessing' }
GtPdfiFreeXrefEntry >> nextFree [
	^nextFree
]

{ #category : 'initialization' }
GtPdfiFreeXrefEntry >> setNextFree: aNextFree [
	nextFree := aNextFree
]
