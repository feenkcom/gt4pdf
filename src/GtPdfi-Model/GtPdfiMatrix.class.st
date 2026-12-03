"
I am a PDF transformation matrix [a b c d e f]. I multiply as PDF does, with row vectors (the receiver is applied first), transform points and answer my scale, rotation and translation; two matrices are equal when their six numbers are.
"
Class {
	#name : 'GtPdfiMatrix',
	#superclass : 'Object',
	#instVars : [
		'a',
		'b',
		'c',
		'd',
		'e',
		'f'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMatrix class >> a: anA b: aB c: aC d: aD e: anE f: anF [
	^self new
		setA: anA
		b: aB
		c: aC
		d: aD
		e: anE
		f: anF
]

{ #category : 'instance creation' }
GtPdfiMatrix class >> fromArray: anArray [
	^self
		a: (anArray at: 1)
		b: (anArray at: 2)
		c: (anArray at: 3)
		d: (anArray at: 4)
		e: (anArray at: 5)
		f: (anArray at: 6)
]

{ #category : 'instance creation' }
GtPdfiMatrix class >> identity [
	^self
		a: 1
		b: 0
		c: 0
		d: 1
		e: 0
		f: 0
]

{ #category : 'instance creation' }
GtPdfiMatrix class >> translation: aPoint [
	^self
		a: 1
		b: 0
		c: 0
		d: 1
		e: aPoint x
		f: aPoint y
]

{ #category : 'comparing' }
GtPdfiMatrix >> = anObject [
	^self class = anObject class and: [self asArray = anObject asArray]
]

{ #category : 'accessing' }
GtPdfiMatrix >> asArray [
	^Array
		with: a
		with: b
		with: c
		with: d
		with: e
		with: f
]

{ #category : 'comparing' }
GtPdfiMatrix >> hash [
	^self asArray hash
]

{ #category : 'arithmetic' }
GtPdfiMatrix >> multipliedBy: aMatrix [
	"PDF 32000-1 §8.3.4: row vectors, so self is applied first, then aMatrix"
	| other |
	other := aMatrix asArray.
	^GtPdfiMatrix
		a: a * (other at: 1) + (b * (other at: 3))
		b: a * (other at: 2) + (b * (other at: 4))
		c: c * (other at: 1) + (d * (other at: 3))
		d: c * (other at: 2) + (d * (other at: 4))
		e: e * (other at: 1) + (f * (other at: 3)) + (other at: 5)
		f: e * (other at: 2) + (f * (other at: 4)) + (other at: 6)
]

{ #category : 'printing' }
GtPdfiMatrix >> printOn: aStream [
	aStream nextPut: $[.
	self asArray do: [:each | aStream print: each] separatedBy: [aStream space].
	aStream nextPut: $]
]

{ #category : 'geometry' }
GtPdfiMatrix >> rotationDegrees [
	"INSTRUCTIONS §14.4: atan2(b, a) in degrees"
	^(b arcTan: a) radiansToDegrees
]

{ #category : 'geometry' }
GtPdfiMatrix >> scaleX [
	^(a * a + (b * b)) sqrt
]

{ #category : 'geometry' }
GtPdfiMatrix >> scaleY [
	^(c * c + (d * d)) sqrt
]

{ #category : 'initialization' }
GtPdfiMatrix >> setA: anA b: aB c: aC d: aD e: anE f: anF [
	a := anA.
	b := aB.
	c := aC.
	d := aD.
	e := anE.
	f := anF
]

{ #category : 'transforming' }
GtPdfiMatrix >> transform: aPoint [
	^(a * aPoint x + (c * aPoint y) + e) @ (b * aPoint x + (d * aPoint y) + f)
]

{ #category : 'geometry' }
GtPdfiMatrix >> translation [
	^e @ f
]
