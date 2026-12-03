"
I am the absent trailer of a scan without revisions, of a revision without trailer, or of a cross-reference table before its trailer is attached. Every key answers GtPdfiNull absent, my dictionary is empty, my table is an empty object table and I have no range.
"
Class {
	#name : 'GtPdfiNoTrailer',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNoTrailer >> at: aKey [
	^GtPdfiNull absent
]

{ #category : 'accessing' }
GtPdfiNoTrailer >> dictionary [
	^GtPdfiDictionary empty
]

{ #category : 'printing' }
GtPdfiNoTrailer >> printOn: aStream [
	aStream nextPutAll: 'no trailer'
]

{ #category : 'accessing' }
GtPdfiNoTrailer >> range [
	^GtPdfiNoRange new
]

{ #category : 'accessing' }
GtPdfiNoTrailer >> table [
	^GtPdfiObjectTable new
]
