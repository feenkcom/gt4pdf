"
I am one operation of a content stream: an operator with its operands, my index and my range in my content source. I answer my key, explanation, graphics state before and after, effect operations and rendered units, and the change I form in a diff. Subclasses specialise this by operation type; only Type3 (d0, d1) and unknown operators use me directly.
"
Class {
	#name : 'GtPdfiOperation',
	#superclass : 'Object',
	#instVars : [
		'index',
		'operator',
		'operands',
		'range',
		'source'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiOperation class >> index: anInteger operator: anOperator operands: anArray range: aRange source: aContentSource [
	^self new
		setIndex: anInteger
		operator: anOperator
		operands: anArray
		range: aRange
		source: aContentSource
]

{ #category : 'tree' }
GtPdfiOperation >> addBlocksTo: aCollection [
]

{ #category : 'tree' }
GtPdfiOperation >> addFormInvocationsTo: aCollection [
]

{ #category : 'tree' }
GtPdfiOperation >> addOperationsTo: aCollection [
	aCollection add: self
]

{ #category : 'attribution' }
GtPdfiOperation >> area [
	"INSTRUCTIONS §8.4.4: the area of an operation is its owner area in its rendering"
	^self rendering areaOf: self
]

{ #category : 'tree' }
GtPdfiOperation >> blockChildren [
	^#()
]

{ #category : 'operation types' }
GtPdfiOperation >> categoryNoun [
	"INSTRUCTIONS §14.2: the category noun of the type"
	^'other'
]

{ #category : 'diff' }
GtPdfiOperation >> changeTo: anOperation [
	"INSTRUCTIONS §14.5: the A operation chooses the class of the change"
	^GtPdfiChangedOperation from: self to: anOperation
]

{ #category : 'diff' }
GtPdfiOperation >> changedCategoryName [
	"INSTRUCTIONS §14.6: <noun> changed"
	^self categoryNoun , ' changed'
]

{ #category : 'accessing' }
GtPdfiOperation >> displayedText [
	^''
]

{ #category : 'effects' }
GtPdfiOperation >> effectArea [
	^self effectOperations inject: GtPdfiNoArea new
		into: [:area :each | area union: each area]
]

{ #category : 'effects' }
GtPdfiOperation >> effectOperations [
	"INSTRUCTIONS §14.3: block delimiters, marked content and generic operations have no effect operations"
	^#()
]

{ #category : 'effects' }
GtPdfiOperation >> effectUnits [
	^self effectOperations flatCollect: [:each | each renderedUnits]
]

{ #category : 'accessing' }
GtPdfiOperation >> explanation [
	^operator explanationOf: self
]

{ #category : 'effects' }
GtPdfiOperation >> fieldsUsed [
	^#()
]

{ #category : 'effects' }
GtPdfiOperation >> followingOperations [
	^source operations allButFirst: index + 1
]

{ #category : 'views' }
GtPdfiOperation >> gtEventsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		events: [self renderedEvents]
		on: aView
		priority: 45)
		question: 'Which rendering events did this operation produce?';
		yourself
]

{ #category : 'views' }
GtPdfiOperation >> gtExplanationFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: self explanation
		on: aView
		title: 'Explanation'
		priority: 15)
		question: 'What does this operation do, with its operands named?';
		yourself
]

{ #category : 'views' }
GtPdfiOperation >> gtGraphicsStateFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Graphics state';
		question: 'How does the graphics state after this operation differ from the state before it?';
		priority: 20;
		items: 
				[self stateBefore fields with: self stateAfter fields
					collect: 
						[:before :after |
						Array
							with: before key
							with: (before value gtDisplayString truncateTo: 120)
							with: (after value gtDisplayString truncateTo: 120)]];
		column: 'Field'
			text: [:each | each first]
			width: 150;
		column: 'Before' text: [:each | each second];
		column: 'After'
			text: 
				[:each |
				| text |
				text := each third asRopedText.
				each second = each third ifFalse: [text bold].
				text]
]

{ #category : 'views' }
GtPdfiOperation >> gtOperandsFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Operands';
		question: 'What are the operands of this operation, and what does each one mean?';
		priority: 25;
		items: 
				[operands asArray withIndexCollect: [:each :position | position -> each]];
		column: 'Name'
			text: 
				[:each |
				self hasNamedOperands
					ifTrue: [operator operandNames at: each key]
					ifFalse: [each key printString]]
			width: 120;
		column: 'Kind'
			text: [:each | each value kindName]
			width: 90;
		column: 'Value'
			text: [:each | each value key truncateWithElipsisTo: 150]
			width: 300;
		column: 'Meaning'
			text: 
				[:each |
				self hasNamedOperands
					ifTrue: [operator meaningOfOperandAt: each key]
					ifFalse: ['']];
		send: [:each | each value]
]

{ #category : 'views' }
GtPdfiOperation >> gtRenderedFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Rendered';
		question: 'Where on the rendered page does this operation have its effect?';
		priority: 40;
		stencil: [self highlightElement]
]

{ #category : 'views' }
GtPdfiOperation >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Where in the content stream is this operation written?';
		priority: 10;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'views' }
GtPdfiOperation >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: [self summaryItems]
		on: aView
		title: 'Summary'
		priority: 30)
		question: 'What are the operator, type, key, range and graphics states of this operation?';
		yourself
]

{ #category : 'testing' }
GtPdfiOperation >> hasNamedOperands [
	^operator operandNames size = operands size
]

{ #category : 'views' }
GtPdfiOperation >> highlightElement [
	"INSTRUCTIONS §14.4: the effect units, so that a Tm or an rg shows what it changes"
	^self rendering highlightElementOf: self effectUnits
]

{ #category : 'views' }
GtPdfiOperation >> highlightElementOf: aCollection within: anArea [
	^self rendering highlightElementOf: aCollection within: anArea
]

{ #category : 'accessing' }
GtPdfiOperation >> index [
	^index
]

{ #category : 'testing' }
GtPdfiOperation >> isClipping [
	^false
]

{ #category : 'testing' }
GtPdfiOperation >> isPathBuilding [
	^false
]

{ #category : 'testing' }
GtPdfiOperation >> isPathPainting [
	^false
]

{ #category : 'testing' }
GtPdfiOperation >> isPresent [
	^true
]

{ #category : 'accessing' }
GtPdfiOperation >> key [
	"INSTRUCTIONS §8.4: the operand keys followed by the operator, separated by single spaces"
	^String streamContents: 
			[:stream |
			operands do: 
					[:each |
					each printKeyOn: stream.
					stream space].
			stream nextPutAll: operator name]
]

{ #category : 'accessing' }
GtPdfiOperation >> matrix [
	^operands size = 6
		ifTrue: [GtPdfiMatrix fromArray: self numbers]
		ifFalse: [GtPdfiMatrix identity]
]

{ #category : 'accessing' }
GtPdfiOperation >> name [
	^operator name
]

{ #category : 'accessing' }
GtPdfiOperation >> nameOperand [
	^operands isEmpty ifTrue: [''] ifFalse: [operands first nameOr: '']
]

{ #category : 'tree' }
GtPdfiOperation >> nodeKindName [
	^'operation (' , operator familyName , ')'
]

{ #category : 'accessing' }
GtPdfiOperation >> number: anIndex or: aDefault [
	^anIndex <= operands size
		ifTrue: [(operands at: anIndex) numberOr: aDefault]
		ifFalse: [aDefault]
]

{ #category : 'accessing' }
GtPdfiOperation >> numbers [
	^(operands collect: [:each | each numberOr: 0]) asArray
]

{ #category : 'accessing' }
GtPdfiOperation >> operands [
	^operands
]

{ #category : 'accessing' }
GtPdfiOperation >> operandsKey [
	^String streamContents: 
			[:stream |
			operands do: [:each | each printKeyOn: stream] separatedBy: [stream space]]
]

{ #category : 'accessing' }
GtPdfiOperation >> operator [
	^operator
]

{ #category : 'attribution' }
GtPdfiOperation >> page [
	^self rendering page
]

{ #category : 'geometry' }
GtPdfiOperation >> pageSpaceName [
	^self rendering pageSpaceName
]

{ #category : 'geometry' }
GtPdfiOperation >> pageSpacePointOf: aPoint in: aGraphicsState [
	"INSTRUCTIONS §14.4: by the CTM to default user space, then to device space when the page has a page dump"
	^self rendering pageSpacePointOf: (aGraphicsState ctm transform: aPoint)
]

{ #category : 'printing' }
GtPdfiOperation >> printOn: aStream [
	aStream
		print: index;
		nextPutAll: ': ';
		nextPutAll: (self key truncateWithElipsisTo: 80)
]

{ #category : 'accessing' }
GtPdfiOperation >> range [
	^range
]

{ #category : 'attribution' }
GtPdfiOperation >> renderedEvents [
	| events |
	events := OrderedCollection new.
	self renderedUnits
		do: [:each | (events identityIncludes: each event) ifFalse: [events add: each event]].
	^events asArray
]

{ #category : 'attribution' }
GtPdfiOperation >> renderedUnits [
	^(self rendering matchesOwnedBy: self) collect: [:each | each actual]
]

{ #category : 'attribution' }
GtPdfiOperation >> rendering [
	^source rendering
]

{ #category : 'initialization' }
GtPdfiOperation >> setIndex: anInteger operator: anOperator operands: anArray range: aRange source: aContentSource [
	index := anInteger.
	operator := anOperator.
	operands := anArray.
	range := aRange.
	source := aContentSource
]

{ #category : 'accessing' }
GtPdfiOperation >> shownStrings [
	^operator shownStringsOf: self
]

{ #category : 'accessing' }
GtPdfiOperation >> source [
	^source
]

{ #category : 'accessing' }
GtPdfiOperation >> stateAfter [
	^source interpreter stateAfter: self
]

{ #category : 'accessing' }
GtPdfiOperation >> stateBefore [
	^source interpreter stateBefore: self
]

{ #category : 'views' }
GtPdfiOperation >> summaryItems [
	^
	{'Index' -> index.
	'Operator' -> operator.
	'Family' -> operator familyName.
	'Type' -> self categoryNoun.
	'Key' -> self key.
	'Range' -> range.
	'Content source' -> source.
	'State before' -> self stateBefore.
	'State after' -> self stateAfter.
	'Effect operations' -> self effectOperations size}
]

{ #category : 'tree' }
GtPdfiOperation >> treeChildren [
	^#()
]

{ #category : 'effects' }
GtPdfiOperation >> usesAnyOf: aCollection [
	^aCollection anySatisfy: [:each | self fieldsUsed includes: each]
]
