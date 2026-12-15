"
I name the resources of one content stream (graphics states, fonts, XObjects) in first-use order and build its resource dictionary.
"
Class {
	#name : 'GtPdfwResourceNames',
	#superclass : 'Object',
	#instVars : [
		'fonts',
		'xObjects',
		'extGStates'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwResourceNames >> count [
	^extGStates size + fonts size + xObjects size
]

{ #category : 'writing' }
GtPdfwResourceNames >> dictionary [
	"WRITER.md §W5.1: only what the content uses, ExtGState, Font, XObject in this order"
	| resources |
	resources := GtPdfwDictionary new.
	
	{'ExtGState' -> extGStates.
	'Font' -> fonts.
	'XObject' -> xObjects}
			do: 
				[:each |
				each value isEmpty
					ifFalse: [resources at: each key put: (self dictionaryOf: each value)]].
	^resources
]

{ #category : 'private' }
GtPdfwResourceNames >> dictionaryOf: aCollection [
	| dictionary |
	dictionary := GtPdfwDictionary new.
	aCollection do: [:each | dictionary at: each key put: each value].
	^dictionary
]

{ #category : 'accessing' }
GtPdfwResourceNames >> entries [
	^(extGStates , fonts , xObjects) asArray
]

{ #category : 'initialization' }
GtPdfwResourceNames >> initialize [
	super initialize.
	extGStates := OrderedCollection new.
	fonts := OrderedCollection new.
	xObjects := OrderedCollection new
]

{ #category : 'private' }
GtPdfwResourceNames >> nameOf: aReference in: aCollection prefix: aString [
	^aCollection
		detect: [:each | each value == aReference]
		ifFound: [:each | each key]
		ifNone: 
			[| name |
			name := aString , (aCollection size + 1) printString.
			aCollection add: name -> aReference.
			name]
]

{ #category : 'naming' }
GtPdfwResourceNames >> nameOfExtGState: aReference [
	"WRITER.md §W5.1: graphics-state names are per content stream, in first-use order"
	^self nameOf: aReference in: extGStates prefix: 'GS'
]

{ #category : 'naming' }
GtPdfwResourceNames >> nameOfFont: aFontResource [
	"WRITER.md §W5.1: font names are document-wide; each content stream lists the fonts it uses once, in first-use order"
	(fonts anySatisfy: [:each | each key = aFontResource name])
		ifFalse: [fonts add: aFontResource name -> aFontResource type0Reference].
	^aFontResource name
]

{ #category : 'naming' }
GtPdfwResourceNames >> nameOfForm: aReference [
	"WRITER.md §W5.1: form names are per content stream, /Fm1, /Fm2, ... in first-use order"
	^self nameOfXObject: aReference prefix: 'Fm'
]

{ #category : 'naming' }
GtPdfwResourceNames >> nameOfImage: aReference [
	"WRITER.md §W5.1: image names are per content stream, /Im1, /Im2, ... in first-use order"
	^self nameOfXObject: aReference prefix: 'Im'
]

{ #category : 'private' }
GtPdfwResourceNames >> nameOfXObject: aReference prefix: aString [
	^xObjects
		detect: [:each | each value == aReference]
		ifFound: [:each | each key]
		ifNone: 
			[| name |
			name := aString
						, ((xObjects select: [:each | each key beginsWith: aString]) size + 1)
								printString.
			xObjects add: name -> aReference.
			name]
]

{ #category : 'printing' }
GtPdfwResourceNames >> printOn: aStream [
	aStream
		print: self count;
		nextPutAll: ' resource names'
]
