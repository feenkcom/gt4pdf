"
I am a graphics-state parameter dictionary that sets the fill alpha (ca) or the stroke alpha (CA); the document writer writes one object per kind and alpha.
"
Class {
	#name : 'GtPdfwGraphicsState',
	#superclass : 'Object',
	#instVars : [
		'key',
		'alpha'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwGraphicsState class >> fillAlpha: aNumber [
	^self new setKey: 'ca' alpha: aNumber
]

{ #category : 'instance creation' }
GtPdfwGraphicsState class >> strokeAlpha: aNumber [
	^self new setKey: 'CA' alpha: aNumber
]

{ #category : 'accessing' }
GtPdfwGraphicsState >> alpha [
	^alpha
]

{ #category : 'writing' }
GtPdfwGraphicsState >> dictionary [
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'ExtGState');
		at: key put: (GtPdfwReal value: alpha);
		yourself
]

{ #category : 'accessing' }
GtPdfwGraphicsState >> key [
	^key
]

{ #category : 'printing' }
GtPdfwGraphicsState >> printOn: aStream [
	aStream
		nextPutAll: key;
		space;
		nextPutAll: (GtPdfwDescriptionText real: alpha)
]

{ #category : 'accessing' }
GtPdfwGraphicsState >> registryKey [
	"WRITER.md §W5.3: one object per distinct kind and alpha as written"
	^
	{key.
	(GtPdfwReal value: alpha) units}
]

{ #category : 'initialization' }
GtPdfwGraphicsState >> setKey: aString alpha: aNumber [
	key := aString.
	alpha := aNumber
]
