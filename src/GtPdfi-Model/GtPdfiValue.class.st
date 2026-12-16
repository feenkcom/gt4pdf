"
I am the abstract root of PDF values, read by the scanner or from the backend dump. I hold my byte range and my owner, the object or trailer through which references resolve (GtPdfiNoValueOwner until adopted), and give safe default answers to queries; my subclasses provide the kind name, the PDF printing and the diff by double dispatch.
"
Class {
	#name : 'GtPdfiValue',
	#superclass : 'Object',
	#instVars : [
		'range',
		'owner'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiValue class >> keyOfNumber: aNumber [
	"INSTRUCTIONS §8.4: 3 decimals in fixed notation, no trailing zeros or point, -0 printed as 0"
	| text |
	text := aNumber printShowingDecimalPlaces: 3.
	text := text copyFrom: 1 to: (text findLast: [:each | each ~= $0]).
	text last = $. ifTrue: [text := text allButLast].
	^(text isEmpty or: [text = '-0']) ifTrue: ['0'] ifFalse: [text]
]

{ #category : 'comparing' }
GtPdfiValue class >> string: aString precedes: anotherString [
	"By code point, as objectdiff.py sorts; Pharo string comparison ignores case"
	1 to: (aString size min: anotherString size)
		do: 
			[:index |
			(aString at: index) asInteger = (anotherString at: index) asInteger
				ifFalse: 
					[^(aString at: index) asInteger < (anotherString at: index) asInteger]].
	^aString size <= anotherString size
]

{ #category : 'annotations' }
GtPdfiValue >> addAnnotationAt: anIndex on: aPage to: aCollection [
	"INSTRUCTIONS §5.5: an /Annots entry that is neither a reference nor a dictionary is no annotation"
]

{ #category : 'text map' }
GtPdfiValue >> addCMapCharTo: aTextMap destination: aValue [
]

{ #category : 'text map' }
GtPdfiValue >> addCMapRangeFrom: anInteger to: aTextMap destination: aValue [
]

{ #category : 'text map' }
GtPdfiValue >> addCMapRangeTextTo: aTextMap code: anInteger offset: anOffset [
]

{ #category : 'text map' }
GtPdfiValue >> addCMapRangeTo: aTextMap high: aValue destination: anotherValue [
]

{ #category : 'text map' }
GtPdfiValue >> addCMapTextTo: aTextMap code: anInteger [
]

{ #category : 'text map' }
GtPdfiValue >> addDifferenceTo: anEncodingTextMap [
]

{ #category : 'diff' }
GtPdfiValue >> addFirstPathIn: aDictionary to: aCollection [
]

{ #category : 'content' }
GtPdfiValue >> addStringsTo: aCollection [
]

{ #category : 'ownership' }
GtPdfiValue >> adoptOwner: anOwner [
	owner := anOwner.
	self childValuesDo: [:each | each adoptOwner: anOwner]
]

{ #category : 'querying' }
GtPdfiValue >> at: aKey [
	^GtPdfiNull absent
]

{ #category : 'text map' }
GtPdfiValue >> baseEncodingEntry [
	^GtPdfiNull absent
]

{ #category : 'querying' }
GtPdfiValue >> booleanOr: aDefault [
	^aDefault
]

{ #category : 'enumerating' }
GtPdfiValue >> childValuesDo: aBlock [
]

{ #category : 'content' }
GtPdfiValue >> colorComponent [
	^self key
]

{ #category : 'diff' }
GtPdfiValue >> comparedValue [
	^self
]

{ #category : 'scanning' }
GtPdfiValue >> decodeDeferredWith: aDecoder for: anObject to: aScanner [
	
]

{ #category : 'querying' }
GtPdfiValue >> decodeFailureDo: aBlock [
]

{ #category : 'querying' }
GtPdfiValue >> decodedOr: aDefault [
	^aDefault
]

{ #category : 'querying' }
GtPdfiValue >> dictionaryOrEmpty [
	^GtPdfiDictionary empty
]

{ #category : 'diff' }
GtPdfiValue >> diffDescription [
	^self printStringLimitedTo: 100
]

{ #category : 'diff' }
GtPdfiValue >> diffStreamWith: aValue at: aPath in: anObjectDiff [
	^aValue diffStreamWithNonStream: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiValue >> diffStreamWithNonStream: aValue at: aPath in: anObjectDiff [
]

{ #category : 'diff' }
GtPdfiValue >> diffStreamWithStream: aStream at: aPath in: anObjectDiff [
	^anObjectDiff compareStream: aStream withNonStream: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWith: aValue at: aPath in: anObjectDiff [
	^self subclassResponsibility
]

{ #category : 'diff' }
GtPdfiValue >> diffWithArray: anArray at: aPath in: anObjectDiff [
	^anObjectDiff changed: anArray to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithBoolean: aBoolean at: aPath in: anObjectDiff [
	^anObjectDiff changed: aBoolean to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithDictionary: aDictionary at: aPath in: anObjectDiff [
	^anObjectDiff changed: aDictionary to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithInteger: anInteger at: aPath in: anObjectDiff [
	^anObjectDiff changed: anInteger to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithName: aName at: aPath in: anObjectDiff [
	^anObjectDiff changed: aName to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithNull: aNull at: aPath in: anObjectDiff [
	^anObjectDiff changed: aNull to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithReal: aReal at: aPath in: anObjectDiff [
	^anObjectDiff changed: aReal to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithReference: aReference at: aPath in: anObjectDiff [
	^anObjectDiff changed: aReference to: self at: aPath
]

{ #category : 'diff' }
GtPdfiValue >> diffWithString: aString at: aPath in: anObjectDiff [
	^anObjectDiff changed: aString to: self at: aPath
]

{ #category : 'text map' }
GtPdfiValue >> differencesItems [
	^#()
]

{ #category : 'copying' }
GtPdfiValue >> effectiveCopyWithScanned: aScannedValue [
	^self copy
]

{ #category : 'querying' }
GtPdfiValue >> filterItems [
	^Array with: self
]

{ #category : 'views' }
GtPdfiValue >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Which bytes of its source make up this value?';
		priority: 20;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiValue >> gtValueTreeFor: aView [
	<gtView>
	^(aView columnedTree)
		title: 'Value tree';
		question: 'What does this value contain, entry by entry?';
		priority: 10;
		items: [self treeRoots];
		children: [:each | each value treeChildren];
		column: 'Key'
			text: [:each | each key]
			width: 180;
		column: 'Kind'
			text: [:each | each value kindName]
			width: 90;
		column: 'Value' text: [:each | each value shortDescription];
		expandUpTo: 1;
		send: [:each | each value spawnTarget]
]

{ #category : 'querying' }
GtPdfiValue >> includesKey: aKey [
	^false
]

{ #category : 'querying' }
GtPdfiValue >> integerOr: aDefault [
	^aDefault
]

{ #category : 'testing' }
GtPdfiValue >> isDictionary [
	^false
]

{ #category : 'testing' }
GtPdfiValue >> isName: aString [
	^false
]

{ #category : 'testing' }
GtPdfiValue >> isNull [
	^false
]

{ #category : 'testing' }
GtPdfiValue >> isNumber [
	^false
]

{ #category : 'diff' }
GtPdfiValue >> isSharedIn: aDictionary [
	^false
]

{ #category : 'testing' }
GtPdfiValue >> isStream [
	^false
]

{ #category : 'querying' }
GtPdfiValue >> items [
	^#()
]

{ #category : 'printing' }
GtPdfiValue >> key [
	"INSTRUCTIONS §8.4: the operand key of an operation key"
	^String streamContents: [:stream | self printKeyOn: stream]
]

{ #category : 'accessing' }
GtPdfiValue >> kindName [
	^self subclassResponsibility
]

{ #category : 'scanning' }
GtPdfiValue >> lengthIn: aScanner before: anOffset [
	^self integerOr: -1
]

{ #category : 'querying' }
GtPdfiValue >> nameOr: aDefault [
	^aDefault
]

{ #category : 'querying' }
GtPdfiValue >> numberOr: aDefault [
	^aDefault
]

{ #category : 'views' }
GtPdfiValue >> objectTreeChildren [
	^self treeChildren
]

{ #category : 'accessing' }
GtPdfiValue >> owner [
	^owner
]

{ #category : 'querying' }
GtPdfiValue >> parameterIntegerOr: anInteger ifInvalid: aBlock [
	^aBlock value
]

{ #category : 'querying' }
GtPdfiValue >> parameterItemsFrom: aValue [
	^Array with: aValue
]

{ #category : 'copying' }
GtPdfiValue >> postCopy [
	super postCopy.
	owner := GtPdfiNoValueOwner new
]

{ #category : 'printing' }
GtPdfiValue >> printKeyOn: aStream [
	self printPdfOn: aStream
]

{ #category : 'printing' }
GtPdfiValue >> printOn: aStream [
	self printPdfOn: aStream
]

{ #category : 'printing' }
GtPdfiValue >> printPdfOn: aStream [
	self subclassResponsibility
]

{ #category : 'content' }
GtPdfiValue >> propertiesIn: aResources [
	"PDF 32000-1 §14.6.2: a name operand names an entry of the /Properties resources"
	^(aResources properties at: (self nameOr: '')) resolved
]

{ #category : 'accessing' }
GtPdfiValue >> range [
	^range
]

{ #category : 'diff' }
GtPdfiValue >> recordFirstVisitIn: aDictionary at: aPath [
]

{ #category : 'querying' }
GtPdfiValue >> rectOr: aDefault [
	^aDefault
]

{ #category : 'querying' }
GtPdfiValue >> referencedObject [
	^GtPdfiMissingObject number: 0
]

{ #category : 'querying' }
GtPdfiValue >> references [
	^Array
		streamContents: [:stream | self referencesDo: [:each | stream nextPut: each]]
]

{ #category : 'enumerating' }
GtPdfiValue >> referencesDo: aBlock [
	self childValuesDo: [:each | each referencesDo: aBlock]
]

{ #category : 'scanning' }
GtPdfiValue >> reportUndecodedFor: anObject to: aScanner [
]

{ #category : 'accessing' }
GtPdfiValue >> resolved [
	^self
]

{ #category : 'querying' }
GtPdfiValue >> resolvedAt: aKey [
	^(self at: aKey) resolved
]

{ #category : 'querying' }
GtPdfiValue >> resolvedIfMissing: aBlock [
	^self
]

{ #category : 'initialization' }
GtPdfiValue >> setRange: aRange [
	range := aRange.
	owner := GtPdfiNoValueOwner new
]

{ #category : 'diff' }
GtPdfiValue >> sharingDescriptionIn: aDictionary [
	^'not shared'
]

{ #category : 'printing' }
GtPdfiValue >> shortDescription [
	^self printStringLimitedTo: 200
]

{ #category : 'content' }
GtPdfiValue >> showFor: anOperation with: anInterpreter [
]

{ #category : 'accessing' }
GtPdfiValue >> spawnTarget [
	^self
]

{ #category : 'accessing' }
GtPdfiValue >> table [
	^owner table
]

{ #category : 'text map' }
GtPdfiValue >> toUnicodeTextMap [
	^GtPdfiNoTextMap new
]

{ #category : 'accessing' }
GtPdfiValue >> treeChildren [
	^#()
]

{ #category : 'views' }
GtPdfiValue >> treeRoots [
	^self treeChildren ifEmpty: [Array with: self kindName -> self]
]
