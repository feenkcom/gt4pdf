"
I am an operation of a colour operator, such as cs, scn or rg. I set the colour space and colour fields of the fill or stroke side chosen by my operator, answer the colour before and after, and produce a GtPdfiChangedColorOperation in a diff.
"
Class {
	#name : 'GtPdfiColorOperation',
	#superclass : 'GtPdfiStateOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiColorOperation >> categoryNoun [
	^'colour'
]

{ #category : 'diff' }
GtPdfiColorOperation >> changeTo: anOperation [
	^GtPdfiChangedColorOperation from: self to: anOperation
]

{ #category : 'accessing' }
GtPdfiColorOperation >> colorAfter [
	^self side colorIn: self stateAfter
]

{ #category : 'accessing' }
GtPdfiColorOperation >> colorBefore [
	^self side colorIn: self stateBefore
]

{ #category : 'effects' }
GtPdfiColorOperation >> fieldsSet [
	^self side fields
]

{ #category : 'views' }
GtPdfiColorOperation >> gtColorFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Colour';
		question: 'How does this operation change the colour space and colour of its side, from before to after?';
		priority: 3;
		items: 
				[Array with: 'before' -> self colorBefore with: 'after' -> self colorAfter];
		column: 'State'
			text: [:each | each key]
			width: 60;
		column: 'Side'
			text: [:each | self side name]
			width: 50;
		column: 'Colour space'
			text: [:each | each value colorSpaceName]
			width: 120;
		column: 'Components'
			text: [:each | each value componentsDescription]
			width: 160;
		column: 'Swatch' stencil: [:each | each value swatchElement];
		send: [:each | each value];
		exportAsDataWithPictures
]

{ #category : 'accessing' }
GtPdfiColorOperation >> side [
	^operator stroking
		ifTrue: [GtPdfiColorSide stroke]
		ifFalse: [GtPdfiColorSide fill]
]
