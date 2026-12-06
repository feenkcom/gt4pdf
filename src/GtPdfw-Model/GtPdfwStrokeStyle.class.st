"
I am how a path is stroked: line width, cap, join and dash. My default is the PDF initial state.
"
Class {
	#name : 'GtPdfwStrokeStyle',
	#superclass : 'Object',
	#instVars : [
		'width',
		'cap',
		'join',
		'dash'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwStrokeStyle class >> default [
	"WRITER.md §W6.1: the PDF initial state"
	^self
		width: 1
		cap: GtPdfwButtCap new
		join: GtPdfwMiterJoin new
		dash: GtPdfwDash solid
]

{ #category : 'instance creation' }
GtPdfwStrokeStyle class >> width: aNumber cap: aLineCap join: aLineJoin dash: aDash [
	^self new
		setWidth: aNumber
		cap: aLineCap
		join: aLineJoin
		dash: aDash
]

{ #category : 'comparing' }
GtPdfwStrokeStyle >> = anObject [
	self == anObject ifTrue: [^true].
	self class = anObject class ifFalse: [^false].
	^width = anObject width and: 
			[cap = anObject cap and: [join = anObject join and: [dash = anObject dash]]]
]

{ #category : 'previewing' }
GtPdfwStrokeStyle >> applyTo: aStrokePainter [
	aStrokePainter width: width asFloat.
	cap applyTo: aStrokePainter.
	join applyTo: aStrokePainter.
	dash applyTo: aStrokePainter
]

{ #category : 'accessing' }
GtPdfwStrokeStyle >> cap [
	^cap
]

{ #category : 'accessing' }
GtPdfwStrokeStyle >> dash [
	^dash
]

{ #category : 'comparing' }
GtPdfwStrokeStyle >> hash [
	^(width hash bitXor: cap hash) bitXor: (join hash bitXor: dash hash)
]

{ #category : 'accessing' }
GtPdfwStrokeStyle >> join [
	^join
]

{ #category : 'printing' }
GtPdfwStrokeStyle >> optionalDescription [
	"WRITER.md §W6.2: only the values that differ from the default"
	^cap descriptionPart , join descriptionPart , dash descriptionPart
]

{ #category : 'printing' }
GtPdfwStrokeStyle >> printOn: aStream [
	aStream
		nextPutAll: self widthDescription;
		nextPutAll: self optionalDescription
]

{ #category : 'initialization' }
GtPdfwStrokeStyle >> setWidth: aNumber cap: aLineCap join: aLineJoin dash: aDash [
	width := aNumber.
	cap := aLineCap.
	join := aLineJoin.
	dash := aDash
]

{ #category : 'accessing' }
GtPdfwStrokeStyle >> width [
	^width
]

{ #category : 'printing' }
GtPdfwStrokeStyle >> widthDescription [
	^'width ' , (GtPdfwDescriptionText real: width)
]

{ #category : 'copying' }
GtPdfwStrokeStyle >> withCap: aLineCap [
	^GtPdfwStrokeStyle
		width: width
		cap: aLineCap
		join: join
		dash: dash
]

{ #category : 'copying' }
GtPdfwStrokeStyle >> withDash: aDash [
	^GtPdfwStrokeStyle
		width: width
		cap: cap
		join: join
		dash: aDash
]

{ #category : 'copying' }
GtPdfwStrokeStyle >> withJoin: aLineJoin [
	^GtPdfwStrokeStyle
		width: width
		cap: cap
		join: aLineJoin
		dash: dash
]

{ #category : 'copying' }
GtPdfwStrokeStyle >> withWidth: aNumber [
	^GtPdfwStrokeStyle
		width: aNumber
		cap: cap
		join: join
		dash: dash
]
