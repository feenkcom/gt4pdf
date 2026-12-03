"
I am one labelled, coloured layer of highlighted areas over pages A and B in a diff picture, with my own areas on each side. I can start hidden and give a toggle button that shows or hides my elements; my class side answers the palette for category layers.
"
Class {
	#name : 'GtPdfiOverlayLayer',
	#superclass : 'Object',
	#instVars : [
		'label',
		'color',
		'areasInA',
		'areasInB',
		'isShown'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiOverlayLayer class >> colorAt: anInteger [
	^self palette at: (anInteger - 1) \\ self palette size + 1
]

{ #category : 'instance creation' }
GtPdfiOverlayLayer class >> label: aString color: aColor areasInA: someAreas areasInB: otherAreas [
	^self
		label: aString
		color: aColor
		areasInA: someAreas
		areasInB: otherAreas
		shown: true
]

{ #category : 'instance creation' }
GtPdfiOverlayLayer class >> label: aString color: aColor areasInA: someAreas areasInB: otherAreas shown: aBoolean [
	^self new
		setLabel: aString
		color: aColor
		areasInA: someAreas
		areasInB: otherAreas
		shown: aBoolean
]

{ #category : 'accessing' }
GtPdfiOverlayLayer class >> palette [
	"Blue, magenta and red are kept for moved blocks, pixel cells and changed glyphs"
	^
	{Color orange.
	Color green darker.
	Color purple.
	Color cyan darker.
	Color brown.
	Color yellow darker.
	Color pink}
]

{ #category : 'accessing' }
GtPdfiOverlayLayer >> areasInA [
	^areasInA
]

{ #category : 'accessing' }
GtPdfiOverlayLayer >> areasInB [
	^areasInB
]

{ #category : 'accessing' }
GtPdfiOverlayLayer >> color [
	^color
]

{ #category : 'accessing' }
GtPdfiOverlayLayer >> hidden [
	"The same layer, hidden until its toggle is clicked"
	^self class
		label: label
		color: color
		areasInA: areasInA
		areasInB: areasInB
		shown: false
]

{ #category : 'accessing' }
GtPdfiOverlayLayer >> label [
	^label
]

{ #category : 'printing' }
GtPdfiOverlayLayer >> printOn: aStream [
	aStream
		nextPutAll: 'layer ';
		nextPutAll: label
]

{ #category : 'initialization' }
GtPdfiOverlayLayer >> setLabel: aString color: aColor areasInA: someAreas areasInB: otherAreas shown: aBoolean [
	label := aString.
	color := aColor.
	areasInA := someAreas asArray.
	areasInB := otherAreas asArray.
	isShown := aBoolean
]

{ #category : 'drawing' }
GtPdfiOverlayLayer >> showInitially: someElements [
	someElements do: 
			[:each |
			each visibility: (isShown
						ifTrue: [BlVisibility visible]
						ifFalse: [BlVisibility hidden])]
]

{ #category : 'drawing' }
GtPdfiOverlayLayer >> swatchColorShown: aBoolean [
	^aBoolean ifTrue: [color] ifFalse: [Color veryLightGray]
]

{ #category : 'drawing' }
GtPdfiOverlayLayer >> toggleButtonFor: someElements [
	"someElements are this layer's elements in one picture; the button shows or hides all of them, its swatch shows whether they are shown"
	| swatch |
	swatch := (BlElement new)
				size: 12 @ 12;
				background: (self swatchColorShown: isShown);
				yourself.
	^(BrButton new)
		aptitude: BrGlamorousButtonWithIconAndLabelAptitude;
		icon: swatch;
		label: label;
		margin: (BlInsets all: 2);
		action: 
				[| shown |
				shown := someElements anySatisfy: [:each | each isVisible].
				someElements do: 
						[:each |
						each visibility: (shown
									ifTrue: [BlVisibility hidden]
									ifFalse: [BlVisibility visible])].
				swatch background: (self swatchColorShown: shown not)];
		yourself
]
