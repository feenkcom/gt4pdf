"
I am an operation that sets part of the graphics state. I am abstract; subclasses answer the fields they set. My effect operations are the following operations that use one of those fields, up to the first operation after which one of them no longer has the value I set; my Effect view shows each field before and after.
"
Class {
	#name : 'GtPdfiStateOperation',
	#superclass : 'GtPdfiOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'effects' }
GtPdfiStateOperation >> effectOperations [
	"INSTRUCTIONS §14.3: the drawing operations that use a field it sets, up to the first operation whose state after differs in one of them"
	| fields state drawn |
	fields := self fieldsSet.
	state := self stateAfter.
	drawn := OrderedCollection new.
	self followingOperations do: 
			[:each |
			(fields allSatisfy: [:field | field isEqualIn: each stateAfter and: state])
				ifFalse: [^drawn asArray].
			(each usesAnyOf: fields) ifTrue: [drawn add: each]].
	^drawn asArray
]

{ #category : 'views' }
GtPdfiStateOperation >> effectViewPriority [
	^1
]

{ #category : 'effects' }
GtPdfiStateOperation >> fieldsSet [
	^self subclassResponsibility
]

{ #category : 'views' }
GtPdfiStateOperation >> gtDrawnWithFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Drawn with';
		question: 'Which drawing operations use the state that this operation sets?';
		priority: 2;
		items: [self effectOperations];
		column: 'Index'
			text: [:each | each index printString]
			width: 50;
		column: 'Operator'
			text: [:each | each name]
			width: 70;
		column: 'Key'
			text: [:each | each key truncateWithElipsisTo: 80]
			width: 300;
		column: 'Text' text: [:each | each displayedText]
]

{ #category : 'views' }
GtPdfiStateOperation >> gtEffectFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Effect';
		question: 'Which graphics state fields does this operation set, and what are their values before and after?';
		priority: self effectViewPriority;
		items: [self fieldsSet];
		column: 'Field'
			text: [:each | each name]
			width: 150;
		column: 'Before'
			text: [:each | (each descriptionIn: self stateBefore) truncateTo: 120];
		column: 'After'
			text: 
				[:each |
				| text |
				text := ((each descriptionIn: self stateAfter) truncateTo: 120)
							asRopedText.
				(each isEqualIn: self stateBefore and: self stateAfter)
					ifFalse: [text bold].
				text]
]
