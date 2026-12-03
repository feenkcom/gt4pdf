"
I hold examples of the typed operations of fixture pages, such as the class of every operation, effect operations and shown characters, and of the typed changes between fixture pairs, mostly the f11 pair: change categories, changed operation classes, operand differences, colour, font, movement and text differences, and effect areas.
"
Class {
	#name : 'GtPdfiOperationTypeExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiOperationTypeExamples >> assertNumber: aNumber equals: anotherNumber [
	self assert: (aNumber - anotherNumber) abs < 0.001
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> assertPoint: aPoint equals: anotherPoint [
	self assertNumber: aPoint x equals: anotherPoint x.
	self assertNumber: aPoint y equals: anotherPoint y
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> categoryCountsOf: aCollection [
	^(aCollection collect: [:each | each name -> each size]) asArray
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> changedOperationOf: anOperatorName [
	^self f11ContentDiff changedOperations
		detect: [:each | each operatorName = anOperatorName]
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> contentDiffOf: aFixtureName and: anotherFixtureName [
	^(GtPdfiDocumentDiff from: (self document: aFixtureName)
		to: (self document: anotherFixtureName)) pageDiffs
		first contentDiff
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> document: aFixtureName [
	^GtPdfiFixtures document: aFixtureName
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> effectIndexesOf: anOperation [
	^(anOperation effectOperations collect: [:each | each index]) asArray
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> expectedClasses: anArray [
	"anArray holds operation indexes followed by the class of those operations"
	| expected |
	expected := Dictionary new.
	1 to: anArray size
		by: 2
		do: 
			[:position |
			(anArray at: position)
				do: [:each | expected at: each put: (anArray at: position + 1)]].
	^expected
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f10InlineImageOperations [
	"EXPECTED-FACTS, Phase-5 facts on the other fixtures: f10"
	<gtExample>
	| operations image |
	operations := (self document: 'f10-inline-images') pages first operations.
	image := self operation: 2 of: operations.
	self assert: image class equals: GtPdfiInlineImageOperation.
	self assert: (self operation: 7 of: operations) class
		equals: GtPdfiInlineImageOperation.
	self
		assert: (image imageEntries
				collect: [:each | each key key -> each value key]) asArray
		equals: 
			{'/W' -> '2'.
			'/H' -> '2'.
			'/CS' -> '/G'.
			'/BPC' -> '8'}.
	self assert: image dataSize equals: 4.
	^image
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11ChangeCategories [
	"EXPECTED-FACTS, Phase-5 facts on f11: 18 differing operations in 15 categories, by count, then by name"
	<gtExample>
	| categories |
	categories := self f11ContentDiff changeCategories.
	self assert: (self categoryCountsOf: categories)
		equals: 
			{'graphics state changed' -> 2.
			'structure inserted' -> 2.
			'text style changed' -> 2.
			'colour changed' -> 1.
			'colour inserted' -> 1.
			'geometry changed' -> 1.
			'graphics state deleted' -> 1.
			'marked content changed' -> 1.
			'placed object changed' -> 1.
			'text changed' -> 1.
			'text inserted' -> 1.
			'text moved' -> 1.
			'text position inserted' -> 1.
			'text style inserted' -> 1.
			'transform changed' -> 1}.
	self assert: (categories inject: 0 into: [:sum :each | sum + each size])
		equals: 18.
	^categories
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11ChangedOperationClasses [
	"EXPECTED-FACTS, Phase-5 facts on f11: the class of every changed operation"
	<gtExample>
	| changes expected |
	changes := self f11ContentDiff changedOperations.
	expected := Dictionary new.
	expected
		at: 'Tj' put: GtPdfiChangedTextShowingOperation;
		at: 'Td' put: GtPdfiChangedTextPositioningOperation;
		at: 'rg' put: GtPdfiChangedColorOperation;
		at: 'Tf' put: GtPdfiChangedFontOperation.
	#('cm' 'w' 're' 'Tc' 'gs' 'Do' 'BDC')
		do: [:each | expected at: each put: GtPdfiChangedOperation].
	self assert: changes size equals: expected size.
	changes
		do: [:each | self assert: each class equals: (expected at: each operatorName)].
	^changes
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11CmOperandDifferences [
	<gtExample>
	| differences |
	differences := (self changedOperationOf: 'cm') operandDifferences.
	self assert: (differences collect: [:each | each name]) asArray
		equals: #('a' 'b' 'c' 'd' 'e' 'f').
	self
		assert: ((differences select: [:each | each isDifferent]) collect: 
					[:each |
					Array
						with: each name
						with: each keyInA
						with: each keyInB
						with: each deltaDescription])
				asArray
		equals: #(#('e' '10' '15' '5')).
	^differences
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11ColorDifference [
	<gtExample>
	| change |
	change := self changedOperationOf: 'rg'.
	self assert: change class equals: GtPdfiChangedColorOperation.
	self assert: change sideName equals: 'fill'.
	self assert: change colorInA colorSpaceName equals: 'DeviceRGB'.
	self assert: change colorInA components equals: #(1 0 0).
	self assert: change colorInB colorSpaceName equals: 'DeviceRGB'.
	self assert: change colorInB components equals: #(0 1 0).
	^change
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11ContentDiff [
	"EXPECTED-FACTS, f11-typed-a / f11-typed-b: the content diff of page 1"
	<gtExample>
	| diff |
	diff := self contentDiffOf: 'f11-typed-a' and: 'f11-typed-b'.
	self assert: diff operationsA size equals: 39.
	self assert: diff operationsB size equals: 44.
	self assert: diff blocksA size equals: 6.
	self assert: diff blocksB size equals: 7.
	self assert: diff movedBlocks isEmpty.
	self
		assert: ((diff blockChanges select: [:each | each kindName = 'changed'])
				collect: [:each | each blockA firstIndex]) asArray
		equals: #(0 9 17 22 32).
	self
		assert: ((diff blockChanges select: [:each | each kindName = 'same'])
				collect: [:each | each blockA firstIndex]) asArray
		equals: #(26).
	self
		assert: ((diff blockChanges select: [:each | each kindName = 'inserted'])
				collect: [:each | each blockB firstIndex -> each blockB lastIndex]) asArray
		equals: {39 -> 43}.
	self
		assert: (diff changedOperations collect: 
					[:each |
					Array
						with: each operatorName
						with: each operationA index
						with: each operationB index])
				asArray
		equals: #(#('cm' 1 1) #('w' 2 2) #('rg' 5 4) #('re' 6 5) #('Tf' 10 9) #('Tc' 11 10) #('Tj' 13 12) #('Td' 14 13) #('gs' 18 18) #('Do' 24 24) #('BDC' 32 32)).
	self
		assert: (diff deletedOperations
				collect: [:each | each operatorName -> each operationA index]) asArray
		equals: {'d' -> 3}.
	self
		assert: (diff insertedOperations
				collect: [:each | each operatorName -> each operationB index]) asArray
		equals: 
			{'g' -> 14.
			'BT' -> 39.
			'Tf' -> 40.
			'Td' -> 41.
			'Tj' -> 42.
			'ET' -> 43}.
	^diff
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11FontDifference [
	<gtExample>
	| change |
	change := self changedOperationOf: 'Tf'.
	self assert: change class equals: GtPdfiChangedFontOperation.
	self assert: change operationA nameOperand equals: 'F1'.
	self assert: change fontInA baseFont equals: 'Helvetica'.
	self assert: change fontInA object number equals: 5.
	self assert: change operationA stateAfter fontSize equals: 12.
	self assert: change operationB nameOperand equals: 'F2'.
	self assert: change fontInB baseFont equals: 'Helvetica-Bold'.
	self assert: change fontInB object number equals: 6.
	self assert: change operationB stateAfter fontSize equals: 14.
	^change
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11Movement [
	"EXPECTED-FACTS, Phase-5 facts on f11: the changed Td moves the line origin 2 points down"
	<gtExample>
	| change |
	change := self changedOperationOf: 'Td'.
	self assert: change operationA index equals: 14.
	self assert: change operationB index equals: 13.
	self assert: change operationA pageSpaceName equals: 'device space'.
	self assertPoint: change lineOriginInA equals: 20 @ 66.
	self assertPoint: change lineOriginInB equals: 20 @ 68.
	self assertPoint: change movement equals: 0 @ 2.
	self assert: (self effectIndexesOf: change operationA) equals: #(15).
	self assert: (self effectIndexesOf: change operationB) equals: #(15).
	self assert: change operationA positionedText equals: 'world'.
	self assert: change operationB positionedText equals: 'world'.
	self assert: change hasSamePositionedText.
	^change
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11ReOperandDifferences [
	<gtExample>
	| differences |
	differences := (self changedOperationOf: 're') operandDifferences.
	self assert: (differences collect: [:each | each name]) asArray
		equals: #('x' 'y' 'width' 'height').
	self
		assert: ((differences select: [:each | each isDifferent]) collect: 
					[:each |
					Array
						with: each name
						with: each keyInA
						with: each keyInB
						with: each deltaDescription])
				asArray
		equals: #(#('width' '60' '70' '10')).
	^differences
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11RgEffectAreas [
	"EXPECTED-FACTS, Phase-5 facts on f11: the changed rg has no own area; its effect area is the area of B"
	<gtExample>
	| change |
	change := self changedOperationOf: 'rg'.
	self assert: change areaInA class equals: GtPdfiNoArea.
	self assert: change areaInB class equals: GtPdfiNoArea.
	self assert: change effectAreaInA bounds asArray equals: #(20 140 80 180).
	self assert: change effectAreaInB bounds asArray equals: #(25 140 95 180).
	self assert: change effectAreaInA rects
		equals: (self operation: 7 of: change operationA source operations) area
				rects.
	self assert: change effectAreaInB rects
		equals: (self operation: 6 of: change operationB source operations) area
				rects.
	^change
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11TcOperandDifferences [
	<gtExample>
	| differences |
	differences := (self changedOperationOf: 'Tc') operandDifferences.
	self
		assert: (differences collect: 
					[:each |
					Array
						with: each name
						with: each keyInA
						with: each keyInB
						with: each deltaDescription])
				asArray
		equals: #(#('spacing' '0' '1' '1')).
	self assert: differences first isDifferent.
	^differences
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11TdEffectAreas [
	"EXPECTED-FACTS, Phase-5 facts on f11: the effect area of the changed Td is the area of the world glyphs"
	<gtExample>
	| change |
	change := self changedOperationOf: 'Td'.
	self assert: change effectAreaInA rects size equals: 5.
	self assert: change effectAreaInA rects
		equals: (self operation: 15 of: change operationA source operations) area
				rects.
	self assert: change effectAreaInB rects
		equals: (self operation: 15 of: change operationB source operations) area
				rects.
	^change
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11TextDifference [
	"EXPECTED-FACTS, Phase-5 facts on f11: Hello -> Hallo is one replaced character"
	<gtExample>
	| change replaced |
	change := self changedOperationOf: 'Tj'.
	self assert: change operationA text equals: 'Hello'.
	self assert: change operationB text equals: 'Hallo'.
	self assert: change characterChanges size equals: 1.
	replaced := change characterChanges first.
	self assert: replaced kindName equals: 'replaced'.
	self assert: replaced characterA index equals: 2.
	self assert: replaced characterB index equals: 2.
	self assert: replaced characterA codeHex equals: '<65>'.
	self assert: replaced characterA text equals: 'e'.
	self assert: replaced characterA unicodeDescription equals: 'U+0065'.
	self assert: replaced characterB codeHex equals: '<61>'.
	self assert: replaced characterB text equals: 'a'.
	self assert: replaced characterB unicodeDescription equals: 'U+0061'.
	^change
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11aDocument [
	<gtExample>
	| document |
	document := self document: 'f11-typed-a'.
	self assert: document pages first operations size equals: 39.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11aEffectOperations [
	"EXPECTED-FACTS, Phase-5 facts on f11: the effect operations of every operation of f11 a"
	<gtExample>
	| operations |
	operations := self f11aOperationClasses.
	self
		assert: (operations collect: [:each | self effectIndexesOf: each]) asArray
		equals: #(#() #(7) #(7) #(7) #(7) #(7) #(7) #(7) #() #() #(13 15) #(13 15 36) #(13) #(13) #(15) #(15) #() #() #(20) #(20) #(20) #() #() #(24) #(24) #() #() #(29) #(29) #(29) #(30) #() #() #() #(36) #(36) #(36) #() #()).
	^operations
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11aHelloShownCharacters [
	"EXPECTED-FACTS, Phase-5 facts on f11: the shown characters of a 13 (Hello)"
	<gtExample>
	| operation characters |
	operation := self operation: 13 of: self f11aOperationClasses.
	characters := operation shownCharacters.
	self assert: (characters collect: [:each | each index]) asArray
		equals: #(1 2 3 4 5).
	self assert: (characters collect: [:each | each codeHex]) asArray
		equals: #('<48>' '<65>' '<6c>' '<6c>' '<6f>').
	self assert: (characters collect: [:each | each text]) asArray
		equals: #('H' 'e' 'l' 'l' 'o').
	self assert: operation text equals: 'Hello'.
	self assertNumber: characters first glyph origin x equals: 20.
	characters do: 
			[:each |
			self assertNumber: each glyph origin y equals: 50.
			self assertNumber: each glyph size equals: 12].
	^characters
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11aOperationClasses [
	"EXPECTED-FACTS, Phase-5 facts on f11: the class of every operation of f11 a"
	<gtExample>
	| operations expected |
	operations := self f11aDocument pages first operations.
	expected := self expectedClasses: 
					{#(0 8 9 16 17 21 22 25 26 31 33 37).
					GtPdfiBlockDelimiterOperation.
					#(1 23).
					GtPdfiTransformOperation.
					#(2 3).
					GtPdfiGraphicsStateOperation.
					#(4 5).
					GtPdfiColorOperation.
					#(6 19 27).
					GtPdfiPathConstructionOperation.
					#(7 20 29).
					GtPdfiPathPaintingOperation.
					#(10 34).
					GtPdfiFontOperation.
					#(11).
					GtPdfiTextStateOperation.
					#(12 14 35).
					GtPdfiTextPositioningOperation.
					#(13 15 36).
					GtPdfiTextShowingOperation.
					#(18).
					GtPdfiExtGStateOperation.
					#(24).
					GtPdfiXObjectOperation.
					#(28).
					GtPdfiClippingOperation.
					#(30).
					GtPdfiShadingOperation.
					#(32 38).
					GtPdfiMarkedContentOperation}.
	self assert: expected size equals: operations size.
	operations
		do: [:each | self assert: each class equals: (expected at: each index)].
	^operations
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11bDocument [
	<gtExample>
	| document |
	document := self document: 'f11-typed-b'.
	self assert: document pages first operations size equals: 44.
	self assert: document findings isEmpty.
	^document
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f11bEffectOperations [
	"EXPECTED-FACTS, Phase-5 facts on f11: the effect operations of f11 b listed there"
	<gtExample>
	| operations |
	operations := self f11bDocument pages first operations.
	#(1 2 3 4 5) do: 
			[:each |
			self assert: (self effectIndexesOf: (self operation: each of: operations))
				equals: #(6)].
	self assert: (self effectIndexesOf: (self operation: 9 of: operations))
		equals: #(12 15).
	self assert: (self effectIndexesOf: (self operation: 10 of: operations))
		equals: #(12 15 36 42).
	self assert: (self effectIndexesOf: (self operation: 13 of: operations))
		equals: #(15).
	self assert: (self effectIndexesOf: (self operation: 14 of: operations))
		equals: #(15 36 42).
	self assert: (self effectIndexesOf: (self operation: 18 of: operations))
		equals: #(20).
	self assert: (self effectIndexesOf: (self operation: 23 of: operations))
		equals: #(24).
	^operations
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f2EffectOperations [
	<gtExample>
	| operations |
	operations := self f2OperationClasses.
	#(1 2 3 4) do: 
			[:each |
			self assert: (self effectIndexesOf: (self operation: each of: operations))
				equals: #(5)].
	#(8 9) do: 
			[:each |
			self assert: (self effectIndexesOf: (self operation: each of: operations))
				equals: #(10)].
	^operations
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f2OperationClasses [
	"EXPECTED-FACTS, Phase-5 facts on the other fixtures: f2 operation classes"
	<gtExample>
	| operations expected |
	operations := (self document: 'f2-shapes-and-text') pages first operations.
	expected := Dictionary new.
	#('q' 'Q' 'BT' 'ET')
		do: [:each | expected at: each put: GtPdfiBlockDelimiterOperation].
	#('rg' 'RG') do: [:each | expected at: each put: GtPdfiColorOperation].
	expected
		at: 'w' put: GtPdfiGraphicsStateOperation;
		at: 're' put: GtPdfiPathConstructionOperation;
		at: 'b' put: GtPdfiPathPaintingOperation;
		at: 'Tf' put: GtPdfiFontOperation;
		at: 'Td' put: GtPdfiTextPositioningOperation;
		at: 'Tj' put: GtPdfiTextShowingOperation.
	self assert: operations size equals: 12.
	operations
		do: [:each | self assert: each class equals: (expected at: each name)].
	^operations
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f2ShownCharacters [
	<gtExample>
	| characters |
	characters := (self operation: 10 of: self f2OperationClasses)
				shownCharacters.
	self assert: (characters collect: [:each | each codeHex]) asArray
		equals: #('<48>' '<69>').
	self assert: (characters collect: [:each | each text]) asArray
		equals: #('H' 'i').
	^characters
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f5OperationTypes [
	"EXPECTED-FACTS, Phase-5 facts on the other fixtures: f5"
	<gtExample>
	| page transform invocation appearance markedContent |
	page := (self document: 'f5-form-and-widget') pages first.
	transform := self operation: 1 of: page operations.
	invocation := self operation: 2 of: page operations.
	self assert: transform class equals: GtPdfiTransformOperation.
	self assert: (self effectIndexesOf: transform) equals: #(2).
	self assert: invocation class equals: GtPdfiXObjectOperation.
	self assert: invocation xObject object number equals: 6.
	self assert: invocation formInvocation contents operations size equals: 3.
	appearance := page appearanceContents first.
	markedContent := self operation: 3 of: appearance operations.
	self assert: markedContent name equals: 'BMC'.
	self assert: markedContent class equals: GtPdfiMarkedContentOperation.
	self assert: (self operation: 9 of: appearance operations) class
		equals: GtPdfiMarkedContentOperation.
	self assert: markedContent block equals: appearance nodes last.
	self assert: markedContent block class equals: GtPdfiMarkedContentBlock.
	^page
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f7ChangeCategories [
	"EXPECTED-FACTS, Phase-5 facts on the other fixtures: f7 has no differing operations"
	<gtExample>
	| categories |
	categories := (self contentDiffOf: 'f7-moved-a' and: 'f7-moved-b')
				changeCategories.
	self assert: categories isEmpty.
	^categories
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f8ChangeCategories [
	<gtExample>
	| categories |
	categories := (self contentDiffOf: 'f8-changed-a' and: 'f8-changed-b')
				changeCategories.
	self assert: (self categoryCountsOf: categories)
		equals: {'colour changed' -> 1}.
	^categories
]

{ #category : 'examples' }
GtPdfiOperationTypeExamples >> f8ColorDifference [
	"EXPECTED-FACTS, Phase-5 facts on the other fixtures: f8"
	<gtExample>
	| changes change |
	changes := (self contentDiffOf: 'f8-changed-a' and: 'f8-changed-b')
				changedOperations.
	self assert: changes size equals: 1.
	change := changes first.
	self assert: change class equals: GtPdfiChangedColorOperation.
	self assert: change sideName equals: 'fill'.
	self assert: change colorInA colorSpaceName equals: 'DeviceRGB'.
	self assert: change colorInA components equals: #(0 0 1).
	self assert: change colorInB colorSpaceName equals: 'DeviceRGB'.
	self assert: change colorInB components equals: #(1 0 0).
	^change
]

{ #category : 'support' }
GtPdfiOperationTypeExamples >> operation: anIndex of: aCollection [
	"Operation indexes are 0-based, as in EXPECTED-FACTS.md"
	^aCollection at: anIndex + 1
]
