"
I compute the Myers shortest edit script between two sequences whose elements compare with =, and answer the matched index pairs (index in from -> index in to) in increasing order. The content diff uses me for blocks, operations and shown characters, and GtPdfiAttribution uses me too.
"
Class {
	#name : 'GtPdfiMyers',
	#superclass : 'Object',
	#instVars : [
		'from',
		'to'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMyers class >> from: aSequence to: anotherSequence [
	^self new setFrom: aSequence to: anotherSequence
]

{ #category : 'accessing' }
GtPdfiMyers >> matchedPairs [
	"Myers 1986: answers the pairs (index in from -> index in to) of a shortest edit script, in increasing order"
	| v trace |
	v := Dictionary new.
	v at: 1 put: 0.
	trace := OrderedCollection new.
	0 to: from size + to size
		do: 
			[:d |
			| snapshot |
			snapshot := Dictionary new.
			d negated to: d
				by: 2
				do: 
					[:k |
					| x y |
					x := (self takesInsertionAt: k step: d in: v)
								ifTrue: [v at: k + 1 ifAbsent: [0]]
								ifFalse: [(v at: k - 1 ifAbsent: [0]) + 1].
					y := x - k.
					[x < from size and: [y < to size and: [(from at: x + 1) = (to at: y + 1)]]]
						whileTrue: 
							[x := x + 1.
							y := y + 1].
					v at: k put: x.
					snapshot at: k put: x.
					(x >= from size and: [y >= to size])
						ifTrue: 
							[trace add: snapshot.
							^self pairsFrom: trace]].
			trace add: snapshot].
	^#()
]

{ #category : 'private' }
GtPdfiMyers >> pairsFrom: aTrace [
	| x y pairs |
	x := from size.
	y := to size.
	pairs := OrderedCollection new.
	aTrace size - 1 to: 1
		by: -1
		do: 
			[:d |
			| previous previousK previousX previousY |
			previous := aTrace at: d.
			previousK := (self
						takesInsertionAt: x - y
						step: d
						in: previous) ifTrue: [x - y + 1] ifFalse: [x - y - 1].
			previousX := previous at: previousK ifAbsent: [0].
			previousY := previousX - previousK.
			[x > previousX and: [y > previousY]] whileTrue: 
					[pairs addFirst: x -> y.
					x := x - 1.
					y := y - 1].
			x := previousX.
			y := previousY].
	[x > 0 and: [y > 0]] whileTrue: 
			[pairs addFirst: x -> y.
			x := x - 1.
			y := y - 1].
	^pairs asArray
]

{ #category : 'initialization' }
GtPdfiMyers >> setFrom: aSequence to: anotherSequence [
	from := aSequence asArray.
	to := anotherSequence asArray
]

{ #category : 'private' }
GtPdfiMyers >> takesInsertionAt: k step: d in: aDictionary [
	"INSTRUCTIONS §8.3: take the insertion when k = -d, or when k ~= d and V[k-1] < V[k+1]"
	^k = d negated or: 
			[k ~= d and: 
					[(aDictionary at: k - 1 ifAbsent: [-1])
						< (aDictionary at: k + 1 ifAbsent: [-1])]]
]
