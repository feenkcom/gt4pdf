"
I compare one raster pixel of pages A and B by red, green and blue. I answer both values in hexadecimal, the B - A delta per channel, the largest delta and a difference colour, and show both pixels and their difference as swatches.
"
Class {
	#name : 'GtPdfiPixelComparison',
	#superclass : 'Object',
	#instVars : [
		'point',
		'valueA',
		'valueB'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPixelComparison class >> point: aPoint valueA: aWord valueB: anotherWord [
	^self new setPoint: aPoint valueA: aWord valueB: anotherWord
]

{ #category : 'comparing' }
GtPdfiPixelComparison >> channel: aShift of: aWord [
	^(aWord bitShift: aShift negated) bitAnd: 255
]

{ #category : 'printing' }
GtPdfiPixelComparison >> channelsDescriptionOf: aWord [
	^'red ' , (self channel: 16 of: aWord) printString , ', green '
		, (self channel: 8 of: aWord) printString , ', blue '
		, (self channel: 0 of: aWord) printString
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> colorOf: aWord [
	^Color
		r: (self channel: 16 of: aWord)
		g: (self channel: 8 of: aWord)
		b: (self channel: 0 of: aWord)
		range: 255
]

{ #category : 'printing' }
GtPdfiPixelComparison >> deltaDescription [
	^', ' join: (#('red' 'green' 'blue') with: self deltas
				collect: 
					[:name :delta |
					name , ' ' , (delta > 0 ifTrue: ['+'] ifFalse: ['']) , delta printString])
]

{ #category : 'comparing' }
GtPdfiPixelComparison >> deltas [
	"B minus A for red, green and blue"
	^#(16 8 0)
		collect: [:each | (self channel: each of: valueB) - (self channel: each of: valueA)]
]

{ #category : 'printing' }
GtPdfiPixelComparison >> description [
	^'pixel ' , point x printString , ', ' , point y printString , ': A '
		, self hexA , ', B '
		, self hexB , ', '
		, (self isSame
				ifTrue: ['the same']
				ifFalse: ['B - A: ' , self deltaDescription])
]

{ #category : 'printing' }
GtPdfiPixelComparison >> differenceDescription [
	^self isSame ifTrue: ['the same'] ifFalse: [self deltaDescription]
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> differenceWord [
	"Equal pixels light grey; differing ones magenta, stronger the more they differ"
	^self isSame
		ifTrue: [16rFFEEEEEE]
		ifFalse: 
			[16rFFFF00FF
				bitOr: ((255 * (0.7 - (0.7 * self largestDelta / 255))) rounded bitShift: 8)]
]

{ #category : 'views' }
GtPdfiPixelComparison >> gtSideBySideFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Side by side';
		question: 'How do the colours of this pixel in A and in B compare?';
		priority: 1;
		stencil: [self sideBySideElement]
]

{ #category : 'printing' }
GtPdfiPixelComparison >> hexA [
	^self hexOf: valueA
]

{ #category : 'printing' }
GtPdfiPixelComparison >> hexB [
	^self hexOf: valueB
]

{ #category : 'printing' }
GtPdfiPixelComparison >> hexOf: aWord [
	^'#'
		, ((aWord bitAnd: 16rFFFFFF) printStringBase: 16 length: 6 padded: true)
]

{ #category : 'testing' }
GtPdfiPixelComparison >> isSame [
	"INSTRUCTIONS §8.4.5: pixels compare by red, green and blue"
	^(valueA bitAnd: 16rFFFFFF) = (valueB bitAnd: 16rFFFFFF)
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> labelOf: aString [
	^(BrLabel new)
		aptitude: BrGlamorousLabelAptitude;
		text: aString;
		margin: (BlInsets top: 4);
		yourself
]

{ #category : 'comparing' }
GtPdfiPixelComparison >> largestDelta [
	^self deltas inject: 0 into: [:max :each | max max: each abs]
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> paneOf: aWord title: aString lines: someStrings [
	"A large swatch of aWord under its title, with someStrings below it"
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal fitContent.
				constraints vertical fitContent];
		margin: (BlInsets right: 30);
		addChild: (self labelOf: aString);
		addChild: ((BlElement new)
					size: 120 @ 120;
					margin: (BlInsets top: 4);
					background: (self colorOf: aWord);
					border: (BlBorder paint: Color veryLightGray width: 1);
					yourself);
		addChildren: (someStrings collect: [:each | self labelOf: each]);
		yourself
]

{ #category : 'accessing' }
GtPdfiPixelComparison >> point [
	"In raster pixels of the page"
	^point
]

{ #category : 'printing' }
GtPdfiPixelComparison >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfiPixelComparison >> setPoint: aPoint valueA: aWord valueB: anotherWord [
	point := aPoint.
	valueA := aWord.
	valueB := anotherWord
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> sideBySideElement [
	"The pixel in A and in B as large swatches with their values, next to the difference as the cell diff draws it"
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		padding: (BlInsets all: 10);
		addChild: (self
					labelOf: 'pixel ' , point x printString , ', ' , point y printString
							, ' (raster pixels)');
		addChild: ((BlElement new)
					layout: BlLinearLayout horizontal;
					constraintsDo: 
							[:constraints |
							constraints horizontal fitContent.
							constraints vertical fitContent];
					margin: (BlInsets top: 10);
					addChild: (self
								paneOf: valueA
								title: 'A'
								lines: (Array with: self hexA with: (self channelsDescriptionOf: valueA)));
					addChild: (self
								paneOf: valueB
								title: 'B'
								lines: (Array with: self hexB with: (self channelsDescriptionOf: valueB)));
					addChild: (self
								paneOf: self differenceWord
								title: 'B - A'
								lines: (Array with: self differenceDescription
										with: 'largest difference ' , self largestDelta printString));
					yourself);
		yourself
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> swatchA [
	^self swatchOf: valueA
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> swatchB [
	^self swatchOf: valueB
]

{ #category : 'drawing' }
GtPdfiPixelComparison >> swatchOf: aWord [
	^(BlElement new)
		size: 14 @ 14;
		background: (self colorOf: aWord);
		border: (BlBorder paint: Color veryLightGray width: 1);
		yourself
]

{ #category : 'accessing' }
GtPdfiPixelComparison >> valueA [
	^valueA
]

{ #category : 'accessing' }
GtPdfiPixelComparison >> valueB [
	^valueB
]
