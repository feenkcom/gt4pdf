"
I am a changed Tf operation. I show, for A and B, the font resource name, the base font, subtype and object number of the font, and the font size in effect after the operation.
"
Class {
	#name : 'GtPdfiChangedFontOperation',
	#superclass : 'GtPdfiChangedOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'diff' }
GtPdfiChangedFontOperation >> fontInA [
	^operationA font
]

{ #category : 'diff' }
GtPdfiChangedFontOperation >> fontInB [
	^operationB font
]

{ #category : 'views' }
GtPdfiChangedFontOperation >> gtFontDifferenceFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Font difference';
		question: 'Which font resource, base font and size does this operation select in A and in B?';
		priority: 5;
		items: [Array with: 'A' -> operationA with: 'B' -> operationB];
		column: 'Document'
			text: [:each | each key]
			width: 70;
		column: 'Resource'
			text: [:each | '/' , each value nameOperand]
			width: 80;
		column: 'Base font'
			text: [:each | each value font baseFont]
			width: 180;
		column: 'Subtype'
			text: [:each | each value font subtype]
			width: 90;
		column: 'Object'
			text: [:each | each value font object number printString]
			width: 60;
		column: 'Size'
			text: [:each | GtPdfiValue keyOfNumber: each value stateAfter fontSize];
		send: [:each | each value font]
]
