"
I am an absent target in the scan: of an xref entry that points to no object, of an object segment or object stream lookup that finds nothing, and of the scanner when no cross-reference table waits for a trailer. I match no object number, have no members or xref sections, have a GtPdfiNoRange as range and ignore an attached trailer.
"
Class {
	#name : 'GtPdfiNoTarget',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'building' }
GtPdfiNoTarget >> attachTrailer: aTrailer [
]

{ #category : 'testing' }
GtPdfiNoTarget >> matchesNumber: aNumber generation: aGeneration [
	^false
]

{ #category : 'accessing' }
GtPdfiNoTarget >> memberAtIndex: anIndex ifAbsent: aBlock [
	^aBlock value
]

{ #category : 'printing' }
GtPdfiNoTarget >> printOn: aStream [
	aStream nextPutAll: 'no target'
]

{ #category : 'accessing' }
GtPdfiNoTarget >> range [
	^GtPdfiNoRange new
]

{ #category : 'accessing' }
GtPdfiNoTarget >> xrefSections [
	^#()
]
