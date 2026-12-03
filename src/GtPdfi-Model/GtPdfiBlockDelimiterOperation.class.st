"
I am an operation that opens or closes a block of a content stream: q and Q, BT and ET, BX and EX, and through my subclass GtPdfiMarkedContentOperation the marked-content operators. I answer the block of my source that I open or close, or a GtPdfiNoBlock when there is none; a diff categorises my changes as structure.
"
Class {
	#name : 'GtPdfiBlockDelimiterOperation',
	#superclass : 'GtPdfiOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiBlockDelimiterOperation >> block [
	^source blocks
		detect: [:each | each opener == self or: [each closer == self]]
		ifNone: [GtPdfiNoBlock new]
]

{ #category : 'operation types' }
GtPdfiBlockDelimiterOperation >> categoryNoun [
	^'structure'
]

{ #category : 'views' }
GtPdfiBlockDelimiterOperation >> gtBlockFor: aView [
	<gtView>
	^(aView forward)
		title: 'Block';
		question: 'Which operations does the block that this operation opens or closes contain?';
		priority: 1;
		object: [self block];
		view: #gtOperationsFor:
]
