"
I am a PDF dictionary with string keys in insertion order. The write mode of the sink I am written on decides whether I am written on one line or one entry per line; once written by the file writer I can no longer change.
"
Class {
	#name : 'GtPdfwDictionary',
	#superclass : 'GtPdfwValue',
	#instVars : [
		'entries',
		'isWritten'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'enumerating' }
GtPdfwDictionary >> associationsDo: aBlock [
	entries do: [:each | aBlock value: each key -> each value]
]

{ #category : 'accessing' }
GtPdfwDictionary >> at: aString [
	^(entries detect: [:each | each key = aString]) value
]

{ #category : 'accessing' }
GtPdfwDictionary >> at: aString ifAbsent: aBlock [
	^entries
		detect: [:each | each key = aString]
		ifFound: [:each | each value]
		ifNone: aBlock
]

{ #category : 'accessing' }
GtPdfwDictionary >> at: aString put: aValue [
	"WRITER.md §W4.2 rule 7: keys in insertion order; an existing key keeps its place"
	self ensureNotWritten.
	entries
		detect: [:each | each key = aString]
		ifFound: [:each | each value: aValue]
		ifNone: [entries add: aString -> aValue].
	^aValue
]

{ #category : 'private' }
GtPdfwDictionary >> ensureNotWritten [
	isWritten
		ifTrue: 
			[GtPdfwWriterError
				signal: 'A dictionary cannot change after it has been written']
]

{ #category : 'testing' }
GtPdfwDictionary >> includesKey: aString [
	^entries anySatisfy: [:each | each key = aString]
]

{ #category : 'initialization' }
GtPdfwDictionary >> initialize [
	super initialize.
	entries := OrderedCollection new.
	isWritten := false
]

{ #category : 'testing' }
GtPdfwDictionary >> isWritten [
	^isWritten
]

{ #category : 'accessing' }
GtPdfwDictionary >> keys [
	^entries asArray collect: [:each | each key]
]

{ #category : 'writing' }
GtPdfwDictionary >> markWritten [
	isWritten := true.
	entries do: [:each | each value markWritten]
]

{ #category : 'accessing' }
GtPdfwDictionary >> size [
	^entries size
]

{ #category : 'accessing' }
GtPdfwDictionary >> treeChildren [
	^entries asArray collect: [:each | each key -> each value]
]

{ #category : 'private' }
GtPdfwDictionary >> writeEntry: anAssociation on: aByteSink [
	(GtPdfwName named: anAssociation key) writeOn: aByteSink.
	aByteSink space.
	anAssociation value writeOn: aByteSink
]

{ #category : 'writing' }
GtPdfwDictionary >> writeOn: aByteSink [
	aByteSink mode writeDictionary: self on: aByteSink
]

{ #category : 'writing' }
GtPdfwDictionary >> writeOnLinesOn: aByteSink [
	aByteSink
		nextPutAscii: '<<';
		lf.
	entries do: 
			[:each |
			self writeEntry: each on: aByteSink.
			aByteSink lf].
	aByteSink nextPutAscii: '>>'
]

{ #category : 'writing' }
GtPdfwDictionary >> writeOnOneLineOn: aByteSink [
	aByteSink nextPutAscii: '<<'.
	entries do: 
			[:each |
			aByteSink space.
			self writeEntry: each on: aByteSink].
	aByteSink nextPutAscii: ' >>'
]
