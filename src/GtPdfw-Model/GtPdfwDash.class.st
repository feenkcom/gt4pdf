"
I am the dash pattern of strokes: dash lengths and a phase; the solid pattern has no lengths.
"
Class {
	#name : 'GtPdfwDash',
	#superclass : 'Object',
	#instVars : [
		'lengths',
		'phase'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDash class >> lengths: aCollection phase: aNumber [
	"A copy: a command never changes after it is created (WRITER.md §W1)"
	^self new setLengths: (Array withAll: aCollection) phase: aNumber
]

{ #category : 'instance creation' }
GtPdfwDash class >> solid [
	^self lengths: #() phase: 0
]

{ #category : 'comparing' }
GtPdfwDash >> = anObject [
	self == anObject ifTrue: [^true].
	self class = anObject class ifFalse: [^false].
	^lengths = anObject lengths and: [phase = anObject phase]
]

{ #category : 'previewing' }
GtPdfwDash >> applyTo: aStrokePainter [
	self isSolid
		ifFalse: 
			[aStrokePainter
				dashPattern: (lengths collect: [:each | each asFloat]) asArray;
				dashOffset: phase asFloat]
]

{ #category : 'printing' }
GtPdfwDash >> description [
	^'[' , (GtPdfwDescriptionText reals: lengths) , '] '
		, (GtPdfwDescriptionText real: phase)
]

{ #category : 'printing' }
GtPdfwDash >> descriptionPart [
	^self isSolid ifTrue: [''] ifFalse: [' dash ' , self description]
]

{ #category : 'comparing' }
GtPdfwDash >> hash [
	^lengths hash bitXor: phase hash
]

{ #category : 'testing' }
GtPdfwDash >> isSolid [
	^lengths isEmpty and: [phase = 0]
]

{ #category : 'accessing' }
GtPdfwDash >> lengths [
	^lengths
]

{ #category : 'writing' }
GtPdfwDash >> operands [
	^
	{GtPdfwArray withAll: (lengths collect: [:each | GtPdfwReal value: each]).
	GtPdfwReal value: phase}
]

{ #category : 'accessing' }
GtPdfwDash >> phase [
	^phase
]

{ #category : 'printing' }
GtPdfwDash >> printOn: aStream [
	aStream
		nextPutAll: 'dash ';
		nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwDash >> setLengths: anArray phase: aNumber [
	lengths := anArray.
	phase := aNumber
]
