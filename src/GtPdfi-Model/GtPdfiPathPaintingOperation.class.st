"
I am an operation of a path painting operator, such as S, f, B or n. My path is the path building operations since the previous painting, and I tell whether it contains a clip. I use the CTM, rendering intent and flatness, plus the fill fields when I fill and the stroke and line fields when I stroke.
"
Class {
	#name : 'GtPdfiPathPaintingOperation',
	#superclass : 'GtPdfiDrawingOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'effects' }
GtPdfiPathPaintingOperation >> appliesClip [
	^self path anySatisfy: [:each | each isClipping]
]

{ #category : 'operation types' }
GtPdfiPathPaintingOperation >> categoryNoun [
	^'painting'
]

{ #category : 'effects' }
GtPdfiPathPaintingOperation >> fieldsUsed [
	"INSTRUCTIONS §14.3: the fill fields when it fills, the stroke and line fields when it strokes"
	^((OrderedCollection new)
		add: GtPdfiCtmField new;
		add: GtPdfiRenderingIntentField new;
		add: GtPdfiFlatnessField new;
		addAll: (operator fills ifTrue: [GtPdfiStateField fillFields] ifFalse: [#()]);
		addAll: (operator strokes
					ifTrue: [GtPdfiStateField strokeFields , GtPdfiStateField lineFields]
					ifFalse: [#()]);
		yourself) asArray
]

{ #category : 'views' }
GtPdfiPathPaintingOperation >> gtPaintingFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Fills' -> operator fills.
			'Strokes' -> operator strokes.
			'Even-odd' -> operator evenOdd.
			'Closes' -> operator closes.
			'Applies a clip' -> self appliesClip.
			'Fill colour' -> (GtPdfiColorSide fill colorIn: self stateBefore).
			'Stroke colour' -> (GtPdfiColorSide stroke colorIn: self stateBefore).
			'Line width' -> self stateBefore lineWidth}]
		on: aView
		title: 'Painting'
		priority: 2)
		question: 'Does this operation fill or stroke its path, and with which rule, colours and line width?';
		yourself
]

{ #category : 'views' }
GtPdfiPathPaintingOperation >> gtPathFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Path';
		question: 'Which path building operations make up the path that this operation paints?';
		priority: 1;
		items: [self path];
		column: 'Index'
			text: [:each | each index printString]
			width: 50;
		column: 'Operator'
			text: [:each | each name]
			width: 70;
		column: 'Key' text: [:each | each key truncateWithElipsisTo: 120]
]

{ #category : 'testing' }
GtPdfiPathPaintingOperation >> isPathPainting [
	^true
]

{ #category : 'effects' }
GtPdfiPathPaintingOperation >> path [
	"INSTRUCTIONS §14.4: the path building operations after the previous path painting operation of the source"
	| path |
	path := OrderedCollection new.
	(source operations first: index) reverseDo: 
			[:each |
			each isPathPainting ifTrue: [^path asArray].
			each isPathBuilding ifTrue: [path addFirst: each]].
	^path asArray
]
