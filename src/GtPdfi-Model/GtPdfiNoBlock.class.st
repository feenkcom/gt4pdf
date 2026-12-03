"
I stand for the missing block of a block delimiter operation that opens or closes no block of its content source: MP and DP open no block, and a closer without a matching opener stays a plain operation. My Operations view explains this.
"
Class {
	#name : 'GtPdfiNoBlock',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'views' }
GtPdfiNoBlock >> gtOperationsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'No block starts or ends with this operation: MP and DP mark a point and open no block, and a closer without a matching opener is unbalanced (it stays a plain operation).'
		on: aView
		title: 'Operations'
		priority: 10)
		question: 'Why does this operation start or end no block?';
		yourself
]

{ #category : 'printing' }
GtPdfiNoBlock >> printOn: aStream [
	aStream nextPutAll: 'no block'
]
