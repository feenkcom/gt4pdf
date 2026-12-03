"
I am an operation of the Do operator. I answer the XObject named by my operand and, when my Do invokes a form, the GtPdfiFormInvocation that holds the form contents, or a GtPdfiNoFormInvocation otherwise; my views show the XObject and the form operations.
"
Class {
	#name : 'GtPdfiXObjectOperation',
	#superclass : 'GtPdfiDrawingOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiXObjectOperation >> categoryNoun [
	^'placed object'
]

{ #category : 'accessing' }
GtPdfiXObjectOperation >> formInvocation [
	^source formInvocations detect: [:each | each operation == self]
		ifNone: [GtPdfiNoFormInvocation new]
]

{ #category : 'views' }
GtPdfiXObjectOperation >> gtFormOperationsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Form operations';
		question: 'Which operations of the form XObject does this operation run?';
		priority: 2;
		object: [self formInvocation];
		view: #gtOperationsFor:
]

{ #category : 'views' }
GtPdfiXObjectOperation >> gtXObjectFor: aView [
	<gtView>
	^(aView forward)
		title: 'XObject';
		question: 'Which XObject does this operation paint?';
		priority: 1;
		object: [self xObject];
		view: #gtSummaryFor:
]

{ #category : 'accessing' }
GtPdfiXObjectOperation >> xObject [
	^source xObjectNamed: self nameOperand
]
