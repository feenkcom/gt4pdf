"
I am an indirect object: its number, generation and value, its byte range, the revision and location where it is defined, and the object table it belongs to. My value adopts me as owner, so references inside it resolve through my table.
"
Class {
	#name : 'GtPdfiIndirectObject',
	#superclass : 'Object',
	#instVars : [
		'number',
		'generation',
		'value',
		'range',
		'revision',
		'location',
		'table'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiIndirectObject class >> number: aNumber generation: aGeneration value: aValue range: aRange revision: aRevision location: aLocation table: aTable [
	^self new
		setNumber: aNumber
		generation: aGeneration
		value: aValue
		range: aRange
		revision: aRevision
		location: aLocation
		table: aTable
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> generation [
	^generation
]

{ #category : 'views' }
GtPdfiIndirectObject >> gtLocationFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Number' -> number.
			'Generation' -> generation.
			'Location' -> location.
			'Range' -> range.
			'Range source' -> range source.
			'Revision' -> revision.
			'Table' -> table}]
		on: aView
		title: 'Location'
		priority: 40)
		question: 'Where is this object stored: at which file offset or object stream index, in which range and revision?';
		yourself
]

{ #category : 'views' }
GtPdfiIndirectObject >> gtReferrersFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		objects: [self referrers]
		on: aView
		title: 'Referrers'
		priority: 30)
		question: 'Which objects refer to this object?';
		yourself
]

{ #category : 'views' }
GtPdfiIndirectObject >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Which bytes define this object in its source?';
		priority: 20;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiIndirectObject >> gtStreamFor: aView [
	<gtView>
	value isStream ifFalse: [^aView empty].
	^(aView forward)
		title: 'Decoded';
		question: 'What is the decoded content of this stream object?';
		priority: 30;
		object: [value];
		view: #gtDecodedFor:
]

{ #category : 'views' }
GtPdfiIndirectObject >> gtValueTreeFor: aView [
	<gtView>
	^(aView forward)
		title: 'Value tree';
		question: 'What is the value of this object, entry by entry?';
		priority: 10;
		object: [value];
		view: #gtValueTreeFor:
]

{ #category : 'testing' }
GtPdfiIndirectObject >> isMissing [
	^false
]

{ #category : 'testing' }
GtPdfiIndirectObject >> isStream [
	^value isStream
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> kindName [
	^value kindName
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> location [
	^location
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> number [
	^number
]

{ #category : 'printing' }
GtPdfiIndirectObject >> printOn: aStream [
	aStream
		print: number;
		space;
		print: generation;
		nextPutAll: ' obj (';
		nextPutAll: self kindName;
		nextPut: $)
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> range [
	^range
]

{ #category : 'querying' }
GtPdfiIndirectObject >> references [
	^value references
]

{ #category : 'querying' }
GtPdfiIndirectObject >> referrers [
	^table referrersOf: self
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> revision [
	^revision
]

{ #category : 'initialization' }
GtPdfiIndirectObject >> setNumber: aNumber generation: aGeneration value: aValue range: aRange revision: aRevision location: aLocation table: aTable [
	number := aNumber.
	generation := aGeneration.
	value := aValue.
	range := aRange.
	revision := aRevision.
	location := aLocation.
	table := aTable.
	value adoptOwner: self
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> table [
	^table
]

{ #category : 'accessing' }
GtPdfiIndirectObject >> value [
	^value
]
