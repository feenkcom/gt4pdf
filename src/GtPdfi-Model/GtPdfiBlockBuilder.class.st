"
I build the block tree of a content source, one operation at a time as its operator directs: I add plain operations, open and close blocks, and expand a Do of a form XObject into a form invocation, at most maximumFormDepth levels deep. A deeper form or an unresolved XObject stays a plain operation with a finding; unmatched closers and blocks left open become one unbalanced-block finding per source.
"
Class {
	#name : 'GtPdfiBlockBuilder',
	#superclass : 'Object',
	#instVars : [
		'source',
		'interpreter',
		'stack',
		'rootNodes',
		'unbalanced'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiBlockBuilder class >> maximumFormDepth [
	"INSTRUCTIONS §5.6: form invocations nest at most 10 levels deep"
	^10
]

{ #category : 'instance creation' }
GtPdfiBlockBuilder class >> source: aContentSource interpreter: anInterpreter [
	^self new setSource: aContentSource interpreter: anInterpreter
]

{ #category : 'building' }
GtPdfiBlockBuilder >> add: aNode [
	stack isEmpty
		ifTrue: [rootNodes add: aNode]
		ifFalse: [stack last addNode: aNode]
]

{ #category : 'building' }
GtPdfiBlockBuilder >> addUnbalancedFinding [
	"INSTRUCTIONS §5.6: one finding per content source with the count; Word exports interleave marked content with q/Q thousands of times"
	unbalanced isEmpty ifTrue: [^self].
	source addFinding: (GtPdfiUnbalancedBlockFinding
				subject: unbalanced first key
				range: unbalanced first key range
				description: unbalanced size printString , ' unbalanced block operations: '
						, ('; ' join: ((unbalanced first: (unbalanced size min: 3))
										collect: [:each | each value]))
							, (unbalanced size > 3 ifTrue: ['; …'] ifFalse: ['']))
]

{ #category : 'building' }
GtPdfiBlockBuilder >> addUnresolvedXObject: anXObject operation: anOperation [
	source addFinding: (GtPdfiUnresolvedResourceFinding
				subject: anOperation
				range: anOperation range
				description: 'XObject /' , anOperation nameOperand , ' of operation '
						, anOperation index printString , ' is not in the resources').
	self add: anOperation
]

{ #category : 'building' }
GtPdfiBlockBuilder >> close: anOperation openedBy: aCollection [
	"INSTRUCTIONS §5.6: a closer that does not match the innermost open block stays a plain operation"
	(stack notEmpty and: [aCollection includes: stack last opener name])
		ifTrue: [^stack removeLast closeWith: anOperation].
	unbalanced add: anOperation
				-> ((self descriptionOf: anOperation) , (stack isEmpty
								ifTrue: [' has no open block to close']
								ifFalse: 
									[' does not close the innermost open block, '
										, (self descriptionOf: stack last opener)])).
	self add: anOperation
]

{ #category : 'building' }
GtPdfiBlockBuilder >> descriptionOf: anOperation [
	^anOperation name , ' (operation ' , anOperation index printString , ')'
]

{ #category : 'building' }
GtPdfiBlockBuilder >> finish [
	"INSTRUCTIONS §5.6: blocks still open at the end of a source are closed there"
	stack reverseDo: 
			[:each |
			unbalanced
				add: each opener -> ((self descriptionOf: each opener)
								, ' is not closed; its block is closed at the end of the contents')].
	self addUnbalancedFinding.
	^rootNodes asArray
]

{ #category : 'building' }
GtPdfiBlockBuilder >> invokeForm: aFormXObject operation: anOperation [
	source depth >= self class maximumFormDepth
		ifTrue: 
			[source addFinding: (GtPdfiUnsupportedFeatureFinding
						subject: anOperation
						range: anOperation range
						description: 'form XObject /' , anOperation nameOperand
								, ' is not expanded: form invocations nest at most '
									, self class maximumFormDepth printString , ' levels deep').
			^self add: anOperation].
	self add: (GtPdfiFormInvocation operation: anOperation
				contents: (GtPdfiFormContents
						form: aFormXObject
						invoker: source
						operation: anOperation
						state: (interpreter state forForm: aFormXObject)))
]

{ #category : 'building' }
GtPdfiBlockBuilder >> open: aBlock [
	self add: aBlock.
	stack addLast: aBlock
]

{ #category : 'initialization' }
GtPdfiBlockBuilder >> setSource: aContentSource interpreter: anInterpreter [
	source := aContentSource.
	interpreter := anInterpreter.
	stack := OrderedCollection new.
	rootNodes := OrderedCollection new.
	unbalanced := OrderedCollection new
]
