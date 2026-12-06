"
I am the abstract style of the page labels from a page on, with a prefix and a start number.
"
Class {
	#name : 'GtPdfwPageLabel',
	#superclass : 'Object',
	#instVars : [
		'prefix',
		'start'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPageLabel class >> prefix: aString [
	^self prefix: aString start: 1
]

{ #category : 'instance creation' }
GtPdfwPageLabel class >> prefix: aString start: anInteger [
	"PDF 32000-1 Table 159: /St must be 1 or more"
	anInteger < 1
		ifTrue: 
			[GtPdfwWriterError
				signal: 'A page label starts at 1 or more, not ' , anInteger printString].
	^self new setPrefix: aString start: anInteger
]

{ #category : 'instance creation' }
GtPdfwPageLabel class >> start: anInteger [
	^self prefix: '' start: anInteger
]

{ #category : 'printing' }
GtPdfwPageLabel >> description [
	"WRITER.md §W6.2: the style, then the prefix and the start when given"
	^'page label ' , self styleDescription , (prefix isEmpty
				ifTrue: ['']
				ifFalse: [' prefix ' , (GtPdfwDescriptionText quoted: prefix)])
		, (start = 1 ifTrue: [''] ifFalse: [' start ' , start printString])
]

{ #category : 'writing' }
GtPdfwPageLabel >> dictionary [
	"WRITER.md §W5.8: /S, then /P when a prefix is given, then /St only when not 1"
	| dictionary |
	dictionary := GtPdfwDictionary new.
	dictionary at: 'S' put: (GtPdfwName named: self styleName).
	prefix isEmpty
		ifFalse: [dictionary at: 'P' put: (GtPdfwLiteralString textString: prefix)].
	start = 1 ifFalse: [dictionary at: 'St' put: (GtPdfwInteger value: start)].
	^dictionary
]

{ #category : 'initialization' }
GtPdfwPageLabel >> initialize [
	super initialize.
	prefix := ''.
	start := 1
]

{ #category : 'accessing' }
GtPdfwPageLabel >> numberText: anInteger [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwPageLabel >> prefix [
	^prefix
]

{ #category : 'printing' }
GtPdfwPageLabel >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwPageLabel >> setPrefix: aString start: anInteger [
	prefix := aString.
	start := anInteger
]

{ #category : 'accessing' }
GtPdfwPageLabel >> start [
	^start
]

{ #category : 'writing' }
GtPdfwPageLabel >> startAt: aPageIndex in: aDocumentWriter [
	aDocumentWriter addLabel: self startingAt: aPageIndex
]

{ #category : 'accessing' }
GtPdfwPageLabel >> styleDescription [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwPageLabel >> styleName [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwPageLabel >> textOfPageIndex: anInteger [
	"The label shown on the anInteger-th page (1-based) of the pages this label applies to"
	^prefix , (self numberText: start + anInteger - 1)
]
