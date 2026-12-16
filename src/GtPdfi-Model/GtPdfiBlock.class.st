"
I am an abstract block of a content stream: the opener operation, the nodes up to its matching closer (operations, nested blocks and form invocations) and the closer, which stays a GtPdfiNoCloser while the block is not closed. Subclasses only name the kind of block: BT...ET, q...Q, BMC or BDC...EMC, BX...EX.
"
Class {
	#name : 'GtPdfiBlock',
	#superclass : 'Object',
	#instVars : [
		'source',
		'opener',
		'closer',
		'nodes'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiBlock class >> source: aContentSource opener: anOperation [
	^self new setSource: aContentSource opener: anOperation
]

{ #category : 'tree' }
GtPdfiBlock >> addBlocksTo: aCollection [
	aCollection add: self
]

{ #category : 'tree' }
GtPdfiBlock >> addFormInvocationsTo: aCollection [
]

{ #category : 'building' }
GtPdfiBlock >> addNode: aNode [
	nodes add: aNode
]

{ #category : 'accessing' }
GtPdfiBlock >> addOperationsTo: aCollection [
	aCollection add: opener.
	nodes do: [:each | each addOperationsTo: aCollection].
	closer addOperationsTo: aCollection
]

{ #category : 'tree' }
GtPdfiBlock >> blockChildren [
	^nodes
]

{ #category : 'building' }
GtPdfiBlock >> checkNestingIn: aBlockBuilder [
	
]

{ #category : 'building' }
GtPdfiBlock >> closeWith: anOperation [
	closer := anOperation
]

{ #category : 'accessing' }
GtPdfiBlock >> closer [
	^closer
]

{ #category : 'views' }
GtPdfiBlock >> gtBlocksFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		contentNodes: [nodes]
		on: aView
		title: 'Blocks'
		priority: 20)
		question: 'Which operations and nested blocks does this block contain?';
		yourself
]

{ #category : 'views' }
GtPdfiBlock >> gtOperationsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		operations: [self operations]
		on: aView
		title: 'Operations'
		priority: 10)
		question: 'Which operations does this block span, from its opener to its closer?';
		yourself
]

{ #category : 'views' }
GtPdfiBlock >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Where in the content stream does this block start?';
		priority: 30;
		object: [opener];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiBlock >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Kind' -> self kindName.
			'Opener' -> opener.
			'Closer' -> closer.
			'Operations' -> self operations size.
			'Source' -> source}]
		on: aView
		title: 'Summary'
		priority: 5)
		question: 'What kind of block is this and which operations open and close it?';
		yourself
]

{ #category : 'accessing' }
GtPdfiBlock >> isClosed [
	^closer isPresent
]

{ #category : 'accessing' }
GtPdfiBlock >> kindName [
	^self subclassResponsibility
]

{ #category : 'tree' }
GtPdfiBlock >> nodeKindName [
	^'block'
]

{ #category : 'accessing' }
GtPdfiBlock >> nodes [
	^nodes
]

{ #category : 'accessing' }
GtPdfiBlock >> opener [
	^opener
]

{ #category : 'accessing' }
GtPdfiBlock >> operations [
	| result |
	result := OrderedCollection new.
	self addOperationsTo: result.
	^result asArray
]

{ #category : 'printing' }
GtPdfiBlock >> printOn: aStream [
	| all |
	all := self operations.
	aStream
		nextPutAll: self kindName;
		nextPutAll: ' (operations ';
		print: all first index;
		nextPutAll: '-';
		print: all last index;
		nextPutAll: (self isClosed ifTrue: [')'] ifFalse: [', not closed)'])
]

{ #category : 'accessing' }
GtPdfiBlock >> range [
	^opener range
]

{ #category : 'initialization' }
GtPdfiBlock >> setSource: aContentSource opener: anOperation [
	source := aContentSource.
	opener := anOperation.
	closer := GtPdfiNoCloser new.
	nodes := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfiBlock >> source [
	^source
]

{ #category : 'accessing' }
GtPdfiBlock >> treeChildren [
	^nodes
]
