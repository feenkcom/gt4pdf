"
I build the block tree of a content source, one operation at a time as its operator directs: I add plain operations, open and close blocks, and expand a Do of a form XObject into a form invocation, at most maximumFormDepth levels deep. A deeper form or an unresolved XObject stays a plain operation with a finding. Apart from the tree, I balance each kind of block on its own: closers with no open block of their kind, a BT inside an open BT and blocks left open become one unbalanced-block finding per source.
"
Class {
	#name : 'GtPdfiBlockBuilder',
	#superclass : 'Object',
	#instVars : [
		'source',
		'interpreter',
		'stack',
		'rootNodes',
		'unbalanced',
		'openOpeners'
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
	"INSTRUCTIONS §5.6: one finding per content source with the count; real files interleave marked content with q/Q thousands of times"
	| ordered |
	unbalanced isEmpty ifTrue: [^self].
	ordered := unbalanced asArray sorted: [:a :b | a key index <= b key index].
	source addFinding: (GtPdfiUnbalancedBlockFinding
				subject: ordered first key
				range: ordered first key range
				description: ordered size printString , ' unbalanced block operations: '
						, ('; '
								join: ((ordered first: (ordered size min: 3)) collect: [:each | each value]))
							, (ordered size > 3 ifTrue: ['; …'] ifFalse: ['']))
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
GtPdfiBlockBuilder >> balance: anOperation openedBy: aCollection [
	"PDF 32000-1 §8.4.2, §9.4.1 and §14.6: each kind of block balances within its own kind, so kinds may interleave"
	| index |
	index := openOpeners findLast: [:each | aCollection includes: each name].
	index = 0
		ifTrue: 
			[^unbalanced add: anOperation
						-> ((self descriptionOf: anOperation) , ' has no open '
								, (' or ' join: aCollection) , ' to close')].
	openOpeners removeIndex: index
]

{ #category : 'building' }
GtPdfiBlockBuilder >> close: anOperation openedBy: aCollection [
	"INSTRUCTIONS §5.6: a closer that does not match the innermost open block stays a plain operation"
	self balance: anOperation openedBy: aCollection.
	(stack notEmpty and: [aCollection includes: stack last opener name])
		ifTrue: [^stack removeLast closeWith: anOperation].
	self add: anOperation
]

{ #category : 'building' }
GtPdfiBlockBuilder >> descriptionOf: anOperation [
	^anOperation name , ' (operation ' , anOperation index printString , ')'
]

{ #category : 'building' }
GtPdfiBlockBuilder >> finish [
	"INSTRUCTIONS §5.6: blocks still open at the end of a source are closed there"
	openOpeners
		do: [:each | unbalanced add: each -> ((self descriptionOf: each) , ' is not closed')].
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
	aBlock checkNestingIn: self.
	self add: aBlock.
	stack addLast: aBlock.
	openOpeners addLast: aBlock opener
]

{ #category : 'building' }
GtPdfiBlockBuilder >> rejectNestedOpener: anOperation [
	"PDF 32000-1 §9.4.1: text objects shall not be nested"
	(openOpeners anySatisfy: [:each | each name = anOperation name])
		ifTrue: 
			[unbalanced add: anOperation
						-> ((self descriptionOf: anOperation) , ' opens inside an open '
								, anOperation name)]
]

{ #category : 'initialization' }
GtPdfiBlockBuilder >> setSource: aContentSource interpreter: anInterpreter [
	source := aContentSource.
	interpreter := anInterpreter.
	stack := OrderedCollection new.
	rootNodes := OrderedCollection new.
	unbalanced := OrderedCollection new.
	openOpeners := OrderedCollection new
]
