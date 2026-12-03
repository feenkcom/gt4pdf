"
I am the decoded content streams of a page that has more than one, joined into one byte source with one LF between them. I remember where each part starts: contentRangeFrom:to: maps a range of my bytes to the part where it starts, and contentOffsetOf: maps back.
"
Class {
	#name : 'GtPdfiConcatenatedContent',
	#superclass : 'GtPdfiByteSource',
	#instVars : [
		'parts'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiConcatenatedContent class >> parts: aCollection name: aString [
	^self new setParts: aCollection name: aString
]

{ #category : 'accessing' }
GtPdfiConcatenatedContent >> contentOffsetOf: aRange [
	^(parts detect: [:each | each value == aRange source]
		ifNone: [0 -> aRange source]) key
		+ aRange start
]

{ #category : 'accessing' }
GtPdfiConcatenatedContent >> contentRangeFrom: aStart to: aStop [
	"INSTRUCTIONS §7.1: an operation belongs to the stream where it starts"
	| part |
	parts isEmpty ifTrue: [^super contentRangeFrom: aStart to: aStop].
	part := self partAt: aStart.
	^GtPdfiByteRange
		source: part value
		start: aStart - part key
		stop: (aStop - part key min: part value size)
]

{ #category : 'accessing' }
GtPdfiConcatenatedContent >> partAt: anOffset [
	^parts reversed detect: [:each | each key <= anOffset]
		ifNone: [parts first]
]

{ #category : 'accessing' }
GtPdfiConcatenatedContent >> parts [
	^parts
]

{ #category : 'initialization' }
GtPdfiConcatenatedContent >> setParts: aCollection name: aString [
	"INSTRUCTIONS §7.1: the decoded streams of the page contents, joined by one LF"
	| offset joined |
	offset := 0.
	parts := OrderedCollection new.
	joined := WriteStream on: (ByteArray new: 1024).
	aCollection do: 
			[:each |
			parts add: offset -> each.
			joined nextPutAll: each bytes.
			offset := offset + each size]
		separatedBy: 
			[joined nextPut: 10.
			offset := offset + 1].
	parts := parts asArray.
	self setBytes: joined contents name: aString
]
