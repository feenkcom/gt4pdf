"
I am the object-level diff of two documents: I walk both object graphs in parallel from the trailer and record a GtPdfiPathDifference for every added, removed or changed resolved value. I skip /Parent, /P, the /Contents of pages and what my noise rules cover, treat two numbers of the same kind within 1/1000 as equal, and compare an object reached again only by where it was first reached.
"
Class {
	#name : 'GtPdfiObjectDiff',
	#superclass : 'Object',
	#instVars : [
		'documentA',
		'documentB',
		'noiseRules',
		'firstPathsA',
		'firstPathsB',
		'differences'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiObjectDiff class >> from: aDocument to: anotherDocument noiseRules: aCollection [
	^self new setFrom: aDocument to: anotherDocument noiseRules: aCollection
]

{ #category : 'building' }
GtPdfiObjectDiff >> add: aValueChange at: aPath [
	differences add: (GtPdfiPathDifference path: aPath change: aValueChange)
]

{ #category : 'building' }
GtPdfiObjectDiff >> changed: aValue to: anotherValue at: aPath [
	self add: (GtPdfiChangedValue from: aValue to: anotherValue) at: aPath
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compare: aValue with: anotherValue at: aPath [
	"INSTRUCTIONS §8.2: an object reached again only records where it was first reached; a reference is compared by the value it refers to"
	| resolved otherResolved |
	(self isNoiseAt: aPath) ifTrue: [^self].
	((aValue isSharedIn: firstPathsA)
		or: [anotherValue isSharedIn: firstPathsB])
			ifTrue: [^self compareSharingOf: aValue with: anotherValue at: aPath].
	aValue recordFirstVisitIn: firstPathsA at: aPath.
	anotherValue recordFirstVisitIn: firstPathsB at: aPath.
	resolved := aValue resolved.
	otherResolved := anotherValue resolved.
	resolved diffStreamWith: otherResolved at: aPath in: self.
	resolved comparedValue
		diffWith: otherResolved comparedValue
		at: aPath
		in: self
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareBytesOf: aString with: anotherString at: aPath [
	aString bytes = anotherString bytes
		ifFalse: [self changed: aString to: anotherString at: aPath]
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareContentOf: aStream with: anotherStream at: aPath [
	(noiseRules
		anySatisfy: [:each | each coversContentOf: aStream and: anotherStream])
			ifTrue: [^self].
	aStream contentBytes = anotherStream contentBytes
		ifFalse: 
			[self add: (GtPdfiChangedValue
						before: aStream
						description: aStream contentDescription
						after: anotherStream
						description: anotherStream contentDescription)
				at: aPath , '#stream']
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareEntriesOf: aDictionary with: anotherDictionary at: aPath [
	"INSTRUCTIONS §8.2: /Parent and /P are not followed, and the content of pages is compared by the content diff"
	| skipsContents |
	skipsContents := ((aDictionary at: 'Type') isName: 'Page')
				or: [(anotherDictionary at: 'Type') isName: 'Page'].
	(self sortedKeysOf: aDictionary and: anotherDictionary) do: 
			[:each |
			((#('Parent' 'P') includes: each)
				or: [skipsContents and: [each = 'Contents']])
					ifFalse: 
						[self
							compareEntry: each
							of: aDictionary
							with: anotherDictionary
							at: aPath , '/' , each]]
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareEntry: aKey of: aDictionary with: anotherDictionary at: aPath [
	(self isNoiseAt: aPath) ifTrue: [^self].
	(aDictionary includesKey: aKey)
		ifFalse: 
			[^self add: (GtPdfiAddedValue value: (anotherDictionary at: aKey)) at: aPath].
	(anotherDictionary includesKey: aKey)
		ifFalse: 
			[^self add: (GtPdfiRemovedValue value: (aDictionary at: aKey)) at: aPath].
	self
		compare: (aDictionary at: aKey)
		with: (anotherDictionary at: aKey)
		at: aPath
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareItem: anIndex of: anArray with: anotherArray at: aPath [
	(self isNoiseAt: aPath) ifTrue: [^self].
	anIndex > anArray items size
		ifTrue: 
			[^self add: (GtPdfiAddedValue value: (anotherArray items at: anIndex))
				at: aPath].
	anIndex > anotherArray items size
		ifTrue: 
			[^self add: (GtPdfiRemovedValue value: (anArray items at: anIndex))
				at: aPath].
	self
		compare: (anArray items at: anIndex)
		with: (anotherArray items at: anIndex)
		at: aPath
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareItemsOf: anArray with: anotherArray at: aPath [
	1 to: (anArray items size max: anotherArray items size)
		do: 
			[:index |
			self
				compareItem: index
				of: anArray
				with: anotherArray
				at: aPath , '[' , (index - 1) printString , ']']
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareNonStream: aValue withStream: aStream at: aPath [
	self add: (GtPdfiChangedValue
				before: aValue
				description: 'no stream'
				after: aStream
				description: 'stream')
		at: aPath , '#stream'
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareNumber: aNumber with: anotherNumber at: aPath [
	"INSTRUCTIONS §8.2: numbers are equal within 1/1000"
	(aNumber value - anotherNumber value) abs <= 0.001
		ifFalse: [self changed: aNumber to: anotherNumber at: aPath]
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareSharingOf: aValue with: anotherValue at: aPath [
	| description otherDescription |
	description := aValue sharingDescriptionIn: firstPathsA.
	otherDescription := anotherValue sharingDescriptionIn: firstPathsB.
	description = otherDescription
		ifFalse: 
			[self add: (GtPdfiChangedValue
						before: aValue
						description: description
						after: anotherValue
						description: otherDescription)
				at: aPath]
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareStream: aStream withNonStream: aValue at: aPath [
	self add: (GtPdfiChangedValue
				before: aStream
				description: 'stream'
				after: aValue
				description: 'no stream')
		at: aPath , '#stream'
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> compareValueOf: aValue with: anotherValue at: aPath [
	aValue value = anotherValue value
		ifFalse: [self changed: aValue to: anotherValue at: aPath]
]

{ #category : 'accessing' }
GtPdfiObjectDiff >> differences [
	^differences
]

{ #category : 'accessing' }
GtPdfiObjectDiff >> documentA [
	^documentA
]

{ #category : 'accessing' }
GtPdfiObjectDiff >> documentB [
	^documentB
]

{ #category : 'views' }
GtPdfiObjectDiff >> gtDifferencesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Differences';
		question: 'Which object paths differ between the two documents, and how?';
		priority: 10;
		items: [differences];
		column: 'Path' text: [:each | each path];
		column: 'Change'
			text: [:each | each change kindName]
			width: 70;
		column: 'A' text: [:each | each change beforeDescription];
		column: 'B' text: [:each | each change afterDescription]
]

{ #category : 'noise' }
GtPdfiObjectDiff >> infoPaths [
	"INSTRUCTIONS §8.1: the Info dictionary is the object of the trailer's /Info, at the path where the walk first reached it"
	| paths |
	paths := OrderedCollection new.
	(documentA trailer dictionary at: 'Info') addFirstPathIn: firstPathsA
		to: paths.
	(documentB trailer dictionary at: 'Info') addFirstPathIn: firstPathsB
		to: paths.
	^paths
]

{ #category : 'noise' }
GtPdfiObjectDiff >> isNoiseAt: aPath [
	^noiseRules anySatisfy: [:each | each coversPath: aPath in: self]
]

{ #category : 'accessing' }
GtPdfiObjectDiff >> noiseRules [
	^noiseRules
]

{ #category : 'printing' }
GtPdfiObjectDiff >> printOn: aStream [
	aStream
		nextPutAll: 'object diff: ';
		print: differences size;
		nextPutAll: ' differences'
]

{ #category : 'initialization' }
GtPdfiObjectDiff >> setFrom: aDocument to: anotherDocument noiseRules: aCollection [
	documentA := aDocument.
	documentB := anotherDocument.
	noiseRules := aCollection asArray.
	firstPathsA := Dictionary new.
	firstPathsB := Dictionary new.
	differences := OrderedCollection new.
	self
		compare: aDocument trailer dictionary
		with: anotherDocument trailer dictionary
		at: 'trailer'
]

{ #category : 'comparing' }
GtPdfiObjectDiff >> sortedKeysOf: aDictionary and: anotherDictionary [
	^((aDictionary keys asSet)
		addAll: anotherDictionary keys;
		yourself) asArray
		sort: [:first :second | GtPdfiValue string: first precedes: second]
]
