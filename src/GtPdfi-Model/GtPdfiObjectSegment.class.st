"
I am an indirect object in the file, n g obj ... endobj. For an object stream (/Type /ObjStm) I also hold its member objects, and for a cross-reference stream (/Type /XRef) its xref section.
"
Class {
	#name : 'GtPdfiObjectSegment',
	#superclass : 'GtPdfiSegment',
	#instVars : [
		'object',
		'members',
		'xrefSections'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiObjectSegment class >> object: anIndirectObject members: aCollection xrefSections: anotherCollection [
	^(self range: anIndirectObject range)
		setObject: anIndirectObject
		members: aCollection
		xrefSections: anotherCollection
]

{ #category : 'views' }
GtPdfiObjectSegment >> gtMembersFor: aView [
	<gtView>
	members isEmpty ifTrue: [^aView empty].
	^(GtPdfiViewSupport
		objects: [members]
		on: aView
		title: 'Members'
		priority: 20)
		question: 'Which objects does this object stream contain?';
		yourself
]

{ #category : 'views' }
GtPdfiObjectSegment >> gtValueTreeFor: aView [
	<gtView>
	^(aView forward)
		title: 'Value tree';
		question: 'What is the value of the object defined by this segment?';
		priority: 5;
		object: [object value];
		view: #gtValueTreeFor:
]

{ #category : 'testing' }
GtPdfiObjectSegment >> isObjectSegment [
	^true
]

{ #category : 'testing' }
GtPdfiObjectSegment >> isObjectStreamNumbered: aNumber [
	^object number = aNumber and: [(object value at: 'Type') isName: 'ObjStm']
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> kindName [
	^'object'
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> label [
	^'object ' , object number printString
]

{ #category : 'testing' }
GtPdfiObjectSegment >> matchesNumber: aNumber generation: aGeneration [
	^object number = aNumber and: [object generation = aGeneration]
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> memberAtIndex: anIndex ifAbsent: aBlock [
	^(anIndex between: 0 and: members size - 1)
		ifTrue: [members at: anIndex + 1]
		ifFalse: [aBlock value]
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> members [
	^members
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> object [
	^object
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> objects [
	^(Array with: object) , members
]

{ #category : 'printing' }
GtPdfiObjectSegment >> printOn: aStream [
	aStream
		nextPutAll: 'object ';
		print: object number;
		space;
		print: object generation;
		space;
		print: range
]

{ #category : 'initialization' }
GtPdfiObjectSegment >> setObject: anIndirectObject members: aCollection xrefSections: anotherCollection [
	object := anIndirectObject.
	members := aCollection asArray.
	xrefSections := anotherCollection asArray
]

{ #category : 'testing' }
GtPdfiObjectSegment >> startsXrefSectionAt: anOffset [
	^xrefSections notEmpty and: [range start = anOffset]
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> trailers [
	^xrefSections collect: [:each | each trailer]
]

{ #category : 'accessing' }
GtPdfiObjectSegment >> xrefSections [
	^xrefSections
]
