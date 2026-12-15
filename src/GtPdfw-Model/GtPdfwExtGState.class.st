"
I am an ExtGState: a graphics-state parameter dictionary that sets the fill alpha (ca) or the stroke alpha (CA). The document writer writes one object per kind and alpha. Not the graphics state itself, which GtPdfwGraphicsStateTracker tracks.
"
Class {
	#name : 'GtPdfwExtGState',
	#superclass : 'Object',
	#instVars : [
		'key',
		'alpha'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwExtGState class >> fillAlpha: aNumber [
	^self new setKey: 'ca' alpha: aNumber
]

{ #category : 'instance creation' }
GtPdfwExtGState class >> strokeAlpha: aNumber [
	^self new setKey: 'CA' alpha: aNumber
]

{ #category : 'accessing' }
GtPdfwExtGState >> alpha [
	^alpha
]

{ #category : 'writing' }
GtPdfwExtGState >> dictionary [
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'ExtGState');
		at: key put: (GtPdfwReal value: alpha);
		yourself
]

{ #category : 'accessing' }
GtPdfwExtGState >> key [
	^key
]

{ #category : 'printing' }
GtPdfwExtGState >> printOn: aStream [
	aStream
		nextPutAll: key;
		space;
		nextPutAll: (GtPdfwDescriptionText real: alpha)
]

{ #category : 'accessing' }
GtPdfwExtGState >> registryKey [
	"WRITER.md §W5.3: one object per distinct kind and alpha as written"
	^
	{key.
	(GtPdfwReal value: alpha) tenThousandths}
]

{ #category : 'initialization' }
GtPdfwExtGState >> setKey: aString alpha: aNumber [
	key := aString.
	alpha := aNumber
]
