"
I am the xref section of a cross-reference stream object (/Type /XRef). My trailer is built from the stream dictionary.
"
Class {
	#name : 'GtPdfiXrefStream',
	#superclass : 'GtPdfiXrefSection',
	#instVars : [
		'object'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiXrefStream class >> scan: aScan object: anIndirectObject entries: aCollection [
	^self new setScan: aScan object: anIndirectObject entries: aCollection
]

{ #category : 'accessing' }
GtPdfiXrefStream >> kindName [
	^'stream'
]

{ #category : 'accessing' }
GtPdfiXrefStream >> object [
	^object
]

{ #category : 'initialization' }
GtPdfiXrefStream >> setScan: aScan object: anIndirectObject entries: aCollection [
	scan := aScan.
	object := anIndirectObject.
	range := anIndirectObject range.
	entries := aCollection asArray
]

{ #category : 'accessing' }
GtPdfiXrefStream >> trailer [
	^GtPdfiTrailer xrefStream: object
]
