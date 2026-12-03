"
I am an abstract source of content stream operations: page contents, a form invoked by Do, an annotation appearance or a form shown on its own. In one walk I tokenize my bytes into operations, interpret them into graphics states and build the block tree, collecting findings. Subclasses provide the bytes, resources, initial state, form depth, title and the page rendering they belong to.
"
Class {
	#name : 'GtPdfiContentSource',
	#superclass : 'Object',
	#instVars : [
		'document',
		'resources',
		'bytes',
		'operations',
		'nodes',
		'interpreter',
		'findings',
		'depth'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'findings' }
GtPdfiContentSource >> addFinding: aFinding [
	^findings add: aFinding
]

{ #category : 'findings' }
GtPdfiContentSource >> addFindingsTo: aDocument [
	self allContentSources
		do: [:source | source findings do: [:each | aDocument addFinding: each]]
]

{ #category : 'attribution' }
GtPdfiContentSource >> addRenderingFindingsOf: aSourceRendering to: aCollection [
]

{ #category : 'accessing' }
GtPdfiContentSource >> allContentSources [
	^(OrderedCollection with: self)
		addAll: (self formInvocations
					flatCollect: [:each | each contents allContentSources]);
		yourself
]

{ #category : 'accessing' }
GtPdfiContentSource >> blocks [
	| result |
	result := OrderedCollection new.
	self nodesIn: nodes do: [:each | each addBlocksTo: result].
	^result asArray
]

{ #category : 'initialization' }
GtPdfiContentSource >> buildFrom: aGraphicsState [
	"Blocks and states are built in one walk, so that a form invocation starts with the state at its Do"
	| builder |
	operations := (GtPdfiContentTokenizer on: bytes) operationsFor: self.
	interpreter := GtPdfiContentInterpreter source: self state: aGraphicsState.
	builder := GtPdfiBlockBuilder source: self interpreter: interpreter.
	operations do: 
			[:each |
			each operator addOperation: each to: builder.
			interpreter interpret: each].
	nodes := builder finish
]

{ #category : 'accessing' }
GtPdfiContentSource >> bytes [
	^bytes
]

{ #category : 'accessing' }
GtPdfiContentSource >> depth [
	^depth
]

{ #category : 'accessing' }
GtPdfiContentSource >> document [
	^document
]

{ #category : 'resources' }
GtPdfiContentSource >> extGStateNamed: aString [
	^resources extGStateNamed: aString
]

{ #category : 'accessing' }
GtPdfiContentSource >> findings [
	^findings
]

{ #category : 'resources' }
GtPdfiContentSource >> fontNamed: aString [
	^resources fontNamed: aString
]

{ #category : 'accessing' }
GtPdfiContentSource >> formInvocations [
	| result |
	result := OrderedCollection new.
	self nodesIn: nodes do: [:each | each addFormInvocationsTo: result].
	^result asArray
]

{ #category : 'views' }
GtPdfiContentSource >> gtBlocksFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		contentNodes: [nodes]
		on: aView
		title: 'Blocks'
		priority: 30)
		question: 'How are the operations of this content source nested in blocks and form invocations?';
		yourself
]

{ #category : 'views' }
GtPdfiContentSource >> gtFindingsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		findings: [findings]
		on: aView
		priority: 40)
		question: 'Which problems were found while reading this content source?';
		yourself
]

{ #category : 'views' }
GtPdfiContentSource >> gtOperationsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		operations: [operations]
		on: aView
		title: 'Operations'
		priority: 10)
		question: 'Which operations does this content source contain, in order?';
		yourself
]

{ #category : 'views' }
GtPdfiContentSource >> gtSourceFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		contentTextOf: self
		on: aView
		title: 'Source'
		priority: 20)
		question: 'What does the decoded content stream of this source look like?';
		yourself
]

{ #category : 'views' }
GtPdfiContentSource >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[self summaryItems , 
					{'Operations' -> operations size.
					'Bytes' -> bytes.
					'Resources' -> resources.
					'Form depth' -> depth.
					'Initial state' -> interpreter initialState.
					'Form invocations' -> self formInvocations.
					'Findings' -> findings}]
		on: aView
		title: 'Summary'
		priority: 5)
		question: 'What does this content source belong to, which resources does it use and how many operations does it have?';
		yourself
]

{ #category : 'accessing' }
GtPdfiContentSource >> interpreter [
	^interpreter
]

{ #category : 'tree' }
GtPdfiContentSource >> nodeKindName [
	^'content source'
]

{ #category : 'accessing' }
GtPdfiContentSource >> nodes [
	^nodes
]

{ #category : 'accessing' }
GtPdfiContentSource >> nodesIn: aCollection do: aBlock [
	aCollection do: 
			[:each |
			aBlock value: each.
			self nodesIn: each blockChildren do: aBlock]
]

{ #category : 'accessing' }
GtPdfiContentSource >> operationNames [
	^(operations collect: [:each | each name]) asArray
]

{ #category : 'accessing' }
GtPdfiContentSource >> operations [
	^operations
]

{ #category : 'printing' }
GtPdfiContentSource >> printOn: aStream [
	aStream
		nextPutAll: self title;
		nextPutAll: ' (';
		print: operations size;
		nextPutAll: ' operations)'
]

{ #category : 'attribution' }
GtPdfiContentSource >> rendering [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiContentSource >> reportedOperatorNames [
	"INSTRUCTIONS §7.6: the names MuPDF's processor would report for these operations"
	| names |
	names := OrderedCollection new.
	operations do: [:each | each operator addReportedNamesOf: each to: names].
	^names asArray
]

{ #category : 'accessing' }
GtPdfiContentSource >> resources [
	^resources
]

{ #category : 'initialization' }
GtPdfiContentSource >> setDocument: aDocument resources: aResources bytes: aByteSource depth: anInteger [
	document := aDocument.
	resources := aResources.
	bytes := aByteSource.
	depth := anInteger.
	findings := OrderedCollection new
]

{ #category : 'views' }
GtPdfiContentSource >> summaryItems [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiContentSource >> title [
	^self subclassResponsibility
]

{ #category : 'tree' }
GtPdfiContentSource >> treeChildren [
	^nodes
]

{ #category : 'resources' }
GtPdfiContentSource >> xObjectNamed: aString [
	^resources xObjectNamed: aString
]
