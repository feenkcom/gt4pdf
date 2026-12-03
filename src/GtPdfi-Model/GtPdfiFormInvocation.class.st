"
I am the node of a block tree that stands for a Do operation invoking a form XObject, together with the GtPdfiFormContents it expands to. My tree children are the nodes of those contents; I count as a form invocation and add no blocks of my own.
"
Class {
	#name : 'GtPdfiFormInvocation',
	#superclass : 'Object',
	#instVars : [
		'operation',
		'contents'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiFormInvocation class >> operation: anOperation contents: aFormContents [
	^self new setOperation: anOperation contents: aFormContents
]

{ #category : 'tree' }
GtPdfiFormInvocation >> addBlocksTo: aCollection [
]

{ #category : 'attribution' }
GtPdfiFormInvocation >> addExpectedUnitsTo: aWalk [
	aWalk addInvocationOf: contents ownedBy: operation
]

{ #category : 'tree' }
GtPdfiFormInvocation >> addFormInvocationsTo: aCollection [
	aCollection add: self
]

{ #category : 'tree' }
GtPdfiFormInvocation >> addOperationsTo: aCollection [
	aCollection add: operation
]

{ #category : 'tree' }
GtPdfiFormInvocation >> blockChildren [
	^#()
]

{ #category : 'accessing' }
GtPdfiFormInvocation >> contents [
	^contents
]

{ #category : 'views' }
GtPdfiFormInvocation >> gtBlocksFor: aView [
	<gtView>
	^(aView forward)
		title: 'Blocks';
		question: 'How are the operations of the invoked form nested in blocks?';
		priority: 20;
		object: [contents];
		view: #gtBlocksFor:
]

{ #category : 'views' }
GtPdfiFormInvocation >> gtOperationsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Operations';
		question: 'Which operations does the invoked form run?';
		priority: 10;
		object: [contents];
		view: #gtOperationsFor:
]

{ #category : 'views' }
GtPdfiFormInvocation >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Where in the content stream is the Do operation that invokes this form?';
		priority: 30;
		object: [operation];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiFormInvocation >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Do' -> operation.
			'Form' -> contents form.
			'Form contents' -> contents.
			'Depth' -> contents depth.
			'State at the Do' -> operation stateBefore.
			'Initial state of the form' -> contents interpreter initialState}]
		on: aView
		title: 'Summary'
		priority: 5)
		question: 'Which form does this Do invoke, at which depth, and with which graphics state does the form start?';
		yourself
]

{ #category : 'tree' }
GtPdfiFormInvocation >> nodeKindName [
	^'form invocation'
]

{ #category : 'accessing' }
GtPdfiFormInvocation >> operation [
	^operation
]

{ #category : 'printing' }
GtPdfiFormInvocation >> printOn: aStream [
	aStream
		print: operation;
		nextPutAll: ' invokes ';
		print: contents
]

{ #category : 'accessing' }
GtPdfiFormInvocation >> range [
	^operation range
]

{ #category : 'initialization' }
GtPdfiFormInvocation >> setOperation: anOperation contents: aFormContents [
	operation := anOperation.
	contents := aFormContents
]

{ #category : 'tree' }
GtPdfiFormInvocation >> treeChildren [
	^contents nodes
]
