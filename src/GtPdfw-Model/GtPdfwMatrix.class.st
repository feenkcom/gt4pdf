"
I am an affine transformation of PDF user space (a b c d e f). a * b applies a first, then b, as PDF's [a] x [b].
"
Class {
	#name : 'GtPdfwMatrix',
	#superclass : 'Object',
	#instVars : [
		'a',
		'b',
		'c',
		'd',
		'e',
		'f'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwMatrix class >> a: aNumber b: bNumber c: cNumber d: dNumber e: eNumber f: fNumber [
	^self new
		setA: aNumber
		b: bNumber
		c: cNumber
		d: dNumber
		e: eNumber
		f: fNumber
]

{ #category : 'instance creation' }
GtPdfwMatrix class >> identity [
	^self
		a: 1
		b: 0
		c: 0
		d: 1
		e: 0
		f: 0
]

{ #category : 'instance creation' }
GtPdfwMatrix class >> rotation: aNumberOfDegrees [
	"WRITER.md §W6.1: counter-clockwise, cos sin -sin cos 0 0"
	| radians |
	radians := aNumberOfDegrees degreesToRadians.
	^self
		a: radians cos
		b: radians sin
		c: radians sin negated
		d: radians cos
		e: 0
		f: 0
]

{ #category : 'instance creation' }
GtPdfwMatrix class >> scale: aNumberOrPoint [
	| factors |
	factors := aNumberOrPoint asPoint.
	^self
		a: factors x
		b: 0
		c: 0
		d: factors y
		e: 0
		f: 0
]

{ #category : 'instance creation' }
GtPdfwMatrix class >> translation: aPoint [
	^self
		a: 1
		b: 0
		c: 0
		d: 1
		e: aPoint x
		f: aPoint y
]

{ #category : 'arithmetic' }
GtPdfwMatrix >> * aMatrix [
	"WRITER.md §W6.1: the receiver applies first, then aMatrix (PDF [a] x [b])"
	^GtPdfwMatrix
		a: a * aMatrix a + (b * aMatrix c)
		b: a * aMatrix b + (b * aMatrix d)
		c: c * aMatrix a + (d * aMatrix c)
		d: c * aMatrix b + (d * aMatrix d)
		e: e * aMatrix a + (f * aMatrix c) + aMatrix e
		f: e * aMatrix b + (f * aMatrix d) + aMatrix f
]

{ #category : 'comparing' }
GtPdfwMatrix >> = anObject [
	self == anObject ifTrue: [^true].
	self class = anObject class ifFalse: [^false].
	^self elements = anObject elements
]

{ #category : 'accessing' }
GtPdfwMatrix >> a [
	^a
]

{ #category : 'converting' }
GtPdfwMatrix >> asBlMatrix [
	^(BlMatrix2D new)
		sx: a asFloat;
		shy: b asFloat;
		shx: c asFloat;
		sy: d asFloat;
		x: e asFloat;
		y: f asFloat;
		yourself
]

{ #category : 'accessing' }
GtPdfwMatrix >> b [
	^b
]

{ #category : 'accessing' }
GtPdfwMatrix >> c [
	^c
]

{ #category : 'accessing' }
GtPdfwMatrix >> d [
	^d
]

{ #category : 'printing' }
GtPdfwMatrix >> description [
	^GtPdfwDescriptionText reals: self elements
]

{ #category : 'accessing' }
GtPdfwMatrix >> e [
	^e
]

{ #category : 'accessing' }
GtPdfwMatrix >> elements [
	^
	{a.
	b.
	c.
	d.
	e.
	f}
]

{ #category : 'accessing' }
GtPdfwMatrix >> f [
	^f
]

{ #category : 'comparing' }
GtPdfwMatrix >> hash [
	^self elements hash
]

{ #category : 'testing' }
GtPdfwMatrix >> isIdentity [
	^self elements = #(1 0 0 1 0 0)
]

{ #category : 'writing' }
GtPdfwMatrix >> operands [
	^self elements collect: [:each | GtPdfwReal value: each]
]

{ #category : 'printing' }
GtPdfwMatrix >> printOn: aStream [
	aStream
		nextPutAll: 'matrix ';
		nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwMatrix >> setA: aNumber b: bNumber c: cNumber d: dNumber e: eNumber f: fNumber [
	a := aNumber.
	b := bNumber.
	c := cNumber.
	d := dNumber.
	e := eNumber.
	f := fNumber
]

{ #category : 'transforming' }
GtPdfwMatrix >> transform: aPoint [
	^(a * aPoint x + (c * aPoint y) + e) @ (b * aPoint x + (d * aPoint y) + f)
]
