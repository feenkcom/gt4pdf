"
I am an operation of page A paired with an operation of page B that has the same operator but a different key. I answer one GtPdfiOperandDifference per operand position and show both effects side by side on the same page region; the operation of A chooses my class in changeTo:, so colour, Tf, text positioning and text showing operations get my subclasses.
"
Class {
	#name : 'GtPdfiChangedOperation',
	#superclass : 'GtPdfiOperationChange',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiChangedOperation >> categoryName [
	^operationA changedCategoryName
]

{ #category : 'collecting' }
GtPdfiChangedOperation >> changedOperations [
	^{self}
]

{ #category : 'views' }
GtPdfiChangedOperation >> gtOperandDifferencesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Operand differences';
		question: 'Which operands differ between the two operations, by how much, and what do they mean?';
		priority: 20;
		items: [self operandDifferences];
		column: 'Name'
			text: [:each | each emphasized: each name]
			width: 120;
		column: 'A'
			text: [:each | each emphasized: (each keyInA truncateWithElipsisTo: 80)]
			width: 220;
		column: 'B'
			text: [:each | each emphasized: (each keyInB truncateWithElipsisTo: 80)]
			width: 220;
		column: 'Δ'
			text: [:each | each emphasized: each deltaDescription]
			width: 100;
		column: 'Meaning' text: [:each | each meaning]
]

{ #category : 'views' }
GtPdfiChangedOperation >> gtSideBySideFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Side by side';
		question: 'How does the effect of this operation look on page A and on page B?';
		priority: 15;
		stencil: [self sideBySideElement]
]

{ #category : 'accessing' }
GtPdfiChangedOperation >> kindName [
	^'changed'
]

{ #category : 'diff' }
GtPdfiChangedOperation >> operandDifferences [
	"INSTRUCTIONS §14.5: one row per operand position, named by the operator when both operations have as many operands as it names"
	| operandsA operandsB operator names isNamed |
	operandsA := operationA operands.
	operandsB := operationB operands.
	operator := operationA operator.
	names := operator operandNames.
	isNamed := names size = operandsA size and: [names size = operandsB size].
	^(1 to: (operandsA size max: operandsB size)) collect: 
			[:position |
			GtPdfiOperandDifference
				name: (isNamed ifTrue: [names at: position] ifFalse: [position printString])
				meaning: (isNamed
						ifTrue: [operator meaningOfOperandAt: position]
						ifFalse: [''])
				operandA: (operandsA at: position ifAbsent: [GtPdfiNoOperand new])
				operandB: (operandsB at: position ifAbsent: [GtPdfiNoOperand new])]
]

{ #category : 'views' }
GtPdfiChangedOperation >> sideBySideElement [
	^self sideBySideElementOf: operationA effectUnits
		and: operationB effectUnits
]

{ #category : 'views' }
GtPdfiChangedOperation >> sideBySideElementOf: someHighlights and: otherHighlights [
	"Both panes show the same page region at the same scale, so a change of size or position stays visible"
	| window |
	window := self effectAreaInA union: self effectAreaInB.
	^GtPdfiViewSupport
		sideBySide: (operationA highlightElementOf: someHighlights within: window)
		title: (GtPdfiViewSupport titleOf: operationA page side: 'A')
		and: (operationB highlightElementOf: otherHighlights within: window)
		title: (GtPdfiViewSupport titleOf: operationB page side: 'B')
]

{ #category : 'views' }
GtPdfiChangedOperation >> summaryItems [
	^super summaryItems , 
			{'Category' -> self categoryName.
			'Effect area in A' -> self effectAreaInA.
			'Effect area in B' -> self effectAreaInB}
]
