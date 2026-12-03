"
I represent a PDF dictionary as associations of GtPdfiName keys to values, in the order they were read. at: answers GtPdfiNull absent for a missing key, and a diff compares my entries key by key.
"
Class {
	#name : 'GtPdfiDictionary',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'associations'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDictionary class >> associations: aCollection [
	^self associations: aCollection range: GtPdfiNoRange new
]

{ #category : 'instance creation' }
GtPdfiDictionary class >> associations: aCollection range: aRange [
	^self new setAssociations: aCollection range: aRange
]

{ #category : 'instance creation' }
GtPdfiDictionary class >> empty [
	^self associations: #()
]

{ #category : 'annotations' }
GtPdfiDictionary >> addAnnotationAt: anIndex on: aPage to: aCollection [
	aCollection add: (GtPdfiDirectAnnotation
				page: aPage
				object: aPage object
				dictionary: self
				annotsIndex: anIndex)
]

{ #category : 'accessing' }
GtPdfiDictionary >> associations [
	^associations
]

{ #category : 'querying' }
GtPdfiDictionary >> at: aKey [
	^self at: aKey ifAbsent: [GtPdfiNull absent]
]

{ #category : 'querying' }
GtPdfiDictionary >> at: aKey ifAbsent: aBlock [
	^(associations detect: [:each | each key value = aKey]
		ifNone: [^aBlock value]) value
]

{ #category : 'text map' }
GtPdfiDictionary >> baseEncodingEntry [
	^self resolvedAt: 'BaseEncoding'
]

{ #category : 'enumerating' }
GtPdfiDictionary >> childValuesDo: aBlock [
	associations do: 
			[:each |
			aBlock value: each key.
			aBlock value: each value]
]

{ #category : 'querying' }
GtPdfiDictionary >> dictionaryOrEmpty [
	^self
]

{ #category : 'diff' }
GtPdfiDictionary >> diffWith: aValue at: aPath in: anObjectDiff [
	^aValue diffWithDictionary: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiDictionary >> diffWithDictionary: aDictionary at: aPath in: anObjectDiff [
	^anObjectDiff compareEntriesOf: aDictionary with: self at: aPath
]

{ #category : 'text map' }
GtPdfiDictionary >> differencesItems [
	^(self resolvedAt: 'Differences') items
]

{ #category : 'querying' }
GtPdfiDictionary >> includesKey: aKey [
	^associations anySatisfy: [:each | each key value = aKey]
]

{ #category : 'testing' }
GtPdfiDictionary >> isDictionary [
	^true
]

{ #category : 'accessing' }
GtPdfiDictionary >> keys [
	^associations collect: [:each | each key value]
]

{ #category : 'enumerating' }
GtPdfiDictionary >> keysAndValuesDo: aBlock [
	associations do: [:each | aBlock value: each key value value: each value]
]

{ #category : 'accessing' }
GtPdfiDictionary >> kindName [
	^'dictionary'
]

{ #category : 'copying' }
GtPdfiDictionary >> postCopy [
	super postCopy.
	associations := associations
				collect: [:each | each key copy -> each value copy]
]

{ #category : 'printing' }
GtPdfiDictionary >> printKeyOn: aStream [
	aStream nextPutAll: '<<'.
	associations do: 
			[:each |
			each key printKeyOn: aStream.
			aStream space.
			each value printKeyOn: aStream]
		separatedBy: [aStream space].
	aStream nextPutAll: '>>'
]

{ #category : 'printing' }
GtPdfiDictionary >> printPdfOn: aStream [
	aStream nextPutAll: '<<'.
	associations do: 
			[:each |
			aStream space.
			each key printPdfOn: aStream.
			aStream space.
			each value printPdfOn: aStream].
	aStream nextPutAll: ' >>'
]

{ #category : 'content' }
GtPdfiDictionary >> propertiesIn: aResources [
	^self
]

{ #category : 'initialization' }
GtPdfiDictionary >> setAssociations: aCollection range: aRange [
	self setRange: aRange.
	associations := aCollection asArray
]

{ #category : 'accessing' }
GtPdfiDictionary >> size [
	^associations size
]

{ #category : 'accessing' }
GtPdfiDictionary >> treeChildren [
	^associations collect: [:each | ('/' , each key value) -> each value]
]
