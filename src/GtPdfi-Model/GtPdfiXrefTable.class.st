"
I am the xref section of a classic xref table. The scanner attaches the trailer that follows me; until then my trailer is GtPdfiNoTrailer.
"
Class {
	#name : 'GtPdfiXrefTable',
	#superclass : 'GtPdfiXrefSection',
	#instVars : [
		'trailer'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiXrefTable class >> scan: aScan range: aRange entries: aCollection [
	^self new setScan: aScan range: aRange entries: aCollection
]

{ #category : 'building' }
GtPdfiXrefTable >> attachTrailer: aTrailer [
	trailer := aTrailer
]

{ #category : 'testing' }
GtPdfiXrefTable >> isTable [
	^true
]

{ #category : 'accessing' }
GtPdfiXrefTable >> kindName [
	^'table'
]

{ #category : 'initialization' }
GtPdfiXrefTable >> setScan: aScan range: aRange entries: aCollection [
	scan := aScan.
	range := aRange.
	entries := aCollection asArray.
	trailer := GtPdfiNoTrailer new
]

{ #category : 'accessing' }
GtPdfiXrefTable >> trailer [
	^trailer
]
