"
I am a trailer dictionary with its byte range and the object table it refers into. I come from a trailer keyword in the file, from the dictionary of a cross-reference stream, or from the trailer in the backend dump.
"
Class {
	#name : 'GtPdfiTrailer',
	#superclass : 'Object',
	#instVars : [
		'dictionary',
		'range',
		'table'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiTrailer class >> dictionary: aDictionary range: aRange table: aTable [
	^self new setDictionary: aDictionary range: aRange table: aTable
]

{ #category : 'instance creation' }
GtPdfiTrailer class >> xrefStream: anIndirectObject [
	^self new setXrefStream: anIndirectObject
]

{ #category : 'accessing' }
GtPdfiTrailer >> at: aKey [
	^dictionary at: aKey
]

{ #category : 'accessing' }
GtPdfiTrailer >> dictionary [
	^dictionary
]

{ #category : 'views' }
GtPdfiTrailer >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Which bytes of the file make up this trailer?';
		priority: 20;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiTrailer >> gtValueTreeFor: aView [
	<gtView>
	^(aView forward)
		title: 'Value tree';
		question: 'Which entries does this trailer dictionary contain?';
		priority: 10;
		object: [dictionary];
		view: #gtValueTreeFor:
]

{ #category : 'printing' }
GtPdfiTrailer >> printOn: aStream [
	aStream nextPutAll: 'trailer '.
	dictionary printPdfOn: aStream
]

{ #category : 'accessing' }
GtPdfiTrailer >> range [
	^range
]

{ #category : 'initialization' }
GtPdfiTrailer >> setDictionary: aDictionary range: aRange table: aTable [
	dictionary := aDictionary.
	range := aRange.
	table := aTable.
	dictionary adoptOwner: self
]

{ #category : 'initialization' }
GtPdfiTrailer >> setXrefStream: anIndirectObject [
	dictionary := anIndirectObject value dictionary.
	range := anIndirectObject range.
	table := anIndirectObject table
]

{ #category : 'accessing' }
GtPdfiTrailer >> table [
	^table
]
