"
I hold examples of the content streams of fixture pages: operations, blocks, graphics and text state, concatenated, form and appearance contents, inline images, codespaces, the operator vocabulary and the cross-check of operator names with the dump. Content findings are shown on fixture bytes whose content stream is overwritten with a short content, read without backend.
"
Class {
	#name : 'GtPdfiContentExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiContentExamples >> assertNumbers: anArray equal: anotherArray [
	self assert: anArray size equals: anotherArray size.
	anArray with: anotherArray
		do: [:actual :expected | self assert: (actual - expected) abs < 0.001]
]

{ #category : 'support' }
GtPdfiContentExamples >> codeCountOf: aContentSource [
	^aContentSource operations inject: 0
		into: 
			[:sum :operation |
			sum + (operation shownStrings inject: 0
						into: 
							[:count :each |
							count + (operation stateBefore font codespace codesOf: each bytes) size])]
]

{ #category : 'support' }
GtPdfiContentExamples >> contentFindingClasses [
	^
	{GtPdfiUnbalancedBlockFinding.
	GtPdfiContentSyntaxFinding.
	GtPdfiOperatorCrossCheckFinding.
	GtPdfiUnresolvedResourceFinding}
]

{ #category : 'support' }
GtPdfiContentExamples >> contentFindingsOf: aDocument [
	^aDocument findings
		select: [:each | self contentFindingClasses includes: each class]
]

{ #category : 'support' }
GtPdfiContentExamples >> document: aFixtureName [
	^GtPdfiFixtures document: aFixtureName
]

{ #category : 'examples' }
GtPdfiContentExamples >> f10CrossCheck [
	<gtExample>
	| document contents |
	document := self document: 'f10-inline-images'.
	contents := document pages first contents.
	self assert: contents reportedOperatorNames
		equals: #('q' 'cm' 'Q' 'q' 'rg' 'cm' 'Q').
	self assert: contents reportedOperatorNames
		equals: document pages first pageDump sources first operatorNames asArray.
	self
		assert: (document findingsOfClass: GtPdfiOperatorCrossCheckFinding) isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f10InlineImages [
	<gtExample>
	| contents image mask |
	contents := (self document: 'f10-inline-images') pages first contents.
	self assert: contents bytes size equals: 124.
	self assert: contents operationNames
		equals: #('q' 'cm' 'BI' 'Q' 'q' 'rg' 'cm' 'BI' 'Q').
	image := contents operations at: 3.
	self assert: image operator class equals: GtPdfiInlineImageOperator.
	self assert: image operandsKey equals: '/W 2 /H 2 /CS /G /BPC 8 <0080c0ff>'.
	self assert: image key equals: '/W 2 /H 2 /CS /G /BPC 8 <0080c0ff> BI'.
	self assert: image operands last bytes equals: #[0 128 192 255].
	mask := contents operations at: 8.
	self assert: mask key equals: '/W 8 /H 1 /IM true <aa> BI'.
	self assert: mask operands last bytes equals: #[170].
	self assert: contents findings isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f1EmptyContents [
	<gtExample>
	| contents |
	contents := (self document: 'f1-minimal') pages first contents.
	self assert: contents operations isEmpty.
	self assert: contents nodes isEmpty.
	self assert: contents findings isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f20CodeCount [
	"The 29 bytes that the page of f20 shows are 23 codes: its Type0 font reads some codes as two bytes"
	<gtExample>
	| contents |
	contents := (GtPdfiFixtures document: 'f20-to-unicode') pages first
				contents.
	self assert: (contents operations inject: 0
				into: 
					[:sum :operation |
					sum + (operation shownStrings inject: 0
								into: [:count :each | count + each bytes size])])
		equals: 29.
	self assert: (self codeCountOf: contents) equals: 23.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f2Blocks [
	<gtExample>
	| contents blocks |
	contents := self f2PageContents.
	blocks := contents nodes.
	self assert: blocks size equals: 2.
	self assert: blocks first class equals: GtPdfiSaveBlock.
	self
		assert: (blocks first operations collect: [:each | each index]) asArray
		equals: (0 to: 6) asArray.
	self assert: blocks last class equals: GtPdfiTextBlock.
	self
		assert: (blocks last operations collect: [:each | each index]) asArray
		equals: (7 to: 11) asArray.
	self assert: (blocks allSatisfy: [:each | each isClosed]).
	^blocks
]

{ #category : 'examples' }
GtPdfiContentExamples >> f2CrossCheck [
	<gtExample>
	| document contents |
	document := self document: 'f2-shapes-and-text'.
	contents := document pages first contents.
	self assert: contents reportedOperatorNames
		equals: document pages first pageDump sources first operatorNames asArray.
	self assert: contents reportedOperatorNames size equals: 12.
	self
		assert: (document findingsOfClass: GtPdfiOperatorCrossCheckFinding) isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f2FontCodes [
	<gtExample>
	| contents state codes |
	contents := self f2PageContents.
	state := (contents operations at: 11) stateBefore.
	self assert: state font class equals: GtPdfiSimpleFont.
	self assert: state font baseFont equals: 'Helvetica'.
	codes := state font codespace
				codesOf: (contents operations at: 11) operands first bytes.
	self assert: codes size equals: 2.
	self assert: codes asArray
		equals: 
			{#[72].
			#[105]}.
	^state font
]

{ #category : 'examples' }
GtPdfiContentExamples >> f2PageContents [
	<gtExample>
	| contents |
	contents := (self document: 'f2-shapes-and-text') pages first contents.
	self assert: contents operationNames
		equals: #('q' 'rg' 'RG' 'w' 're' 'b' 'Q' 'BT' 'Tf' 'Td' 'Tj' 'ET').
	self assert: (contents operations collect: [:each | each index]) asArray
		equals: (0 to: 11) asArray.
	self assert: contents bytes
		equals: (contents document table resolve: 4) value decoded.
	self assert: (contents operations at: 5) range start equals: 24.
	self assert: (contents operations at: 5) range stop equals: 39.
	self assert: (contents operations at: 5) key equals: '20 20 100 50 re'.
	self assert: (contents operations at: 11) key equals: '<4869> Tj'.
	self assert: contents findings isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f2RectangleExplanation [
	<gtExample>
	| operation |
	operation := self f2PageContents operations at: 5.
	self assert: operation operator class
		equals: GtPdfiPathConstructionOperator.
	self assert: operation explanation
		equals: '20 20 100 50 re: append a rectangle, x 20, y 20, width 100, height 50.'.
	^operation
]

{ #category : 'examples' }
GtPdfiContentExamples >> f2StateBeforeFill [
	<gtExample>
	| state |
	state := (self f2PageContents operations at: 6) stateBefore.
	self assert: state ctm equals: GtPdfiMatrix identity.
	self assert: state fillColorSpace equals: 'DeviceRGB'.
	self assertNumbers: state fillColor equal: #(1 0 0).
	self assert: state strokeColorSpace equals: 'DeviceRGB'.
	self assertNumbers: state strokeColor equal: #(0 0 1).
	self assert: state lineWidth equals: 2.
	^state
]

{ #category : 'examples' }
GtPdfiContentExamples >> f2StateBeforeShow [
	<gtExample>
	| show state |
	show := self f2PageContents operations at: 11.
	state := show stateBefore.
	self assert: state fillColorSpace equals: 'DeviceGray'.
	self assertNumbers: state fillColor equal: #(0).
	self assert: state strokeColorSpace equals: 'DeviceGray'.
	self assertNumbers: state strokeColor equal: #(0).
	self assert: state lineWidth equals: 1.
	self assert: state fontName equals: 'F1'.
	self assert: state fontSize equals: 12.
	self assertNumbers: state textMatrix asArray equal: #(1 0 0 1 20 150).
	self assertNumbers: state lineMatrix asArray equal: #(1 0 0 1 20 150).
	self assert: state isApproximate not.
	self assert: show stateAfter isApproximate.
	^show
]

{ #category : 'support' }
GtPdfiContentExamples >> f2WithContent: aString [
	^(self fixture: 'f2-shapes-and-text' object: 4 withContent: aString) pages
		first contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f3ConcatenatedContents [
	<gtExample>
	| document contents added |
	document := self document: 'f3-incremental-update'.
	contents := document pages first contents.
	self
		assert: (contents streamObjects collect: [:each | each number]) asArray
		equals: #(4 6).
	self assert: contents operationNames
		equals: #('q' 'rg' 'RG' 'w' 're' 'b' 'Q' 'BT' 'Tf' 'Td' 'Tj' 'ET' 'g' 're' 'f').
	self assert: contents bytes size
		equals: (document table resolve: 4) value decoded size + 1
				+ (document table resolve: 6) value decoded size.
	added := contents operations at: 13.
	self assert: added range source
		equals: (document table resolve: 6) value decoded.
	self assert: added range start equals: 0.
	self assert: (contents operations at: 1) range source
		equals: (document table resolve: 4) value decoded.
	self assert: (self contentFindingsOf: document) isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f5AppearanceContents [
	<gtExample>
	| page contents marked |
	page := (self document: 'f5-form-and-widget') pages first.
	self assert: page appearanceContents size equals: 1.
	contents := page appearanceContents first.
	self assert: contents annotation equals: page annotations first.
	self assert: contents form object number equals: 8.
	self assert: contents operationNames
		equals: #('g' 're' 'S' 'BMC' 'BT' 'Tf' 'Td' 'Tj' 'ET' 'EMC').
	self assert: contents form bbox asArray equals: #(0 0 80 20).
	self assert: contents nodes size equals: 4.
	marked := contents nodes last.
	self assert: marked class equals: GtPdfiMarkedContentBlock.
	self assert: marked nodes size equals: 1.
	self assert: marked nodes first class equals: GtPdfiTextBlock.
	self assertNumbers: contents interpreter initialState ctm asArray
		equal: #(1 0 0 1 20 20).
	self assert: contents findings isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f5CrossCheck [
	<gtExample>
	| document contents |
	document := self document: 'f5-form-and-widget'.
	contents := document pages first contents.
	self assert: contents reportedOperatorNames equals: #('q' 'cm' 'Q').
	self assert: contents reportedOperatorNames
		equals: document pages first pageDump sources first operatorNames asArray.
	self
		assert: (document findingsOfClass: GtPdfiOperatorCrossCheckFinding) isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> f5FormState [
	<gtExample>
	| contents invocation do state |
	contents := self f5PageContents.
	invocation := contents formInvocations first.
	do := invocation operation.
	state := (invocation contents operations at: 3) stateBefore.
	self assertNumbers: state ctm asArray equal: #(1 0 0 1 100 100).
	self assert: state fillColorSpace equals: 'DeviceRGB'.
	self assertNumbers: state fillColor equal: #(0 0 1).
	self assert: do stateAfter ctm equals: do stateBefore ctm.
	self assert: do stateAfter fillColorSpace equals: 'DeviceGray'.
	self assertNumbers: do stateAfter fillColor equal: #(0).
	^invocation
]

{ #category : 'examples' }
GtPdfiContentExamples >> f5PageContents [
	<gtExample>
	| contents invocation |
	contents := (self document: 'f5-form-and-widget') pages first contents.
	self assert: contents operationNames equals: #('q' 'cm' 'Do' 'Q').
	self assert: contents formInvocations size equals: 1.
	invocation := contents formInvocations first.
	self assert: invocation operation equals: (contents operations at: 3).
	self assert: invocation contents form object number equals: 6.
	self assert: invocation contents operationNames equals: #('rg' 're' 'f').
	self assert: invocation contents form bbox asArray equals: #(0 0 50 50).
	self assert: invocation contents depth equals: 1.
	self assert: contents nodes first nodes last equals: invocation.
	^contents
]

{ #category : 'support' }
GtPdfiContentExamples >> fixture: aFixtureName object: aNumber withContent: aString [
	| bytes old new |
	bytes := GtPdfiFixtures sourceBytes: aFixtureName.
	old := ((GtPdfiFixtures scan: aFixtureName) table resolve: aNumber) value
				raw.
	self assert: aString size <= old size.
	new := (aString
				, (String new: old size - aString size withAll: Character space))
					asByteArray.
	^GtPdfiDocument
		bytes: (bytes copyReplaceAll: old with: new)
		name: aFixtureName , ' with content ' , aString
		backend: GtPdfiNoBackend new
]

{ #category : 'examples' }
GtPdfiContentExamples >> fixturesOperations [
	<gtExample>
	| expected |
	expected := Dictionary new.
	expected
		at: 'f6-object-streams' put: #('rg' 're' 'f');
		at: 'f7-moved-a' put: #('q' 'rg' 're' 'f' 'Q' 'q' 'rg' 're' 'f' 'Q');
		at: 'f7-moved-b' put: #('q' 'rg' 're' 'f' 'Q' 'q' 'rg' 're' 'f' 'Q');
		at: 'f8-changed-a' put: #('rg' 're' 'f');
		at: 'f8-changed-b' put: #('rg' 're' 'f');
		at: 'f9-predictor-and-filters' put: #('rg' 're' 'f').
	expected keysAndValuesDo: 
			[:name :names |
			self assert: (self document: name) pages first contents operationNames
				equals: names].
	self
		assert: (self document: 'f8-changed-a') pages first operations first key
		equals: '0 0 1 rg'.
	self
		assert: (self document: 'f8-changed-b') pages first operations first key
		equals: '1 0 0 rg'.
	^expected
]

{ #category : 'examples' }
GtPdfiContentExamples >> fixturesWithoutContentFindings [
	<gtExample>
	| documents |
	documents := GtPdfiFixtures fixtureNames
				collect: [:each | self document: each].
	documents
		do: [:each | self assert: (self contentFindingsOf: each) isEmpty].
	^documents
]

{ #category : 'examples' }
GtPdfiContentExamples >> identityCodespace [
	<gtExample>
	| codespace |
	codespace := GtPdfiCodespace twoByte.
	self assert: (codespace codesOf: #[0 72 0 105 7])
		equals: 
			{#[0 72].
			#[0 105].
			#[7]}.
	self assert: (GtPdfiCodespace oneByte codesOf: #[72 105]) size equals: 2.
	self
		assert: (GtPdfiCodespace
				fromCMap: (GtPdfiDecodedStream bytes: 'begincmap endcmap' asByteArray
						name: 'empty CMap'))
					ranges
		equals: GtPdfiCodespace twoByte ranges.
	^codespace
]

{ #category : 'examples' }
GtPdfiContentExamples >> interleavedMarkedContentAndSave [
	"PDF 32000-1 §14.6: marked content and q/Q each balance within their own kind; their interleaving is no finding"
	<gtExample>
	| contents marked save |
	contents := self f2WithContent: '/P <<>> BDC q EMC Q'.
	self assert: contents operationNames equals: #('BDC' 'q' 'EMC' 'Q').
	self assert: contents nodes size equals: 1.
	marked := contents nodes first.
	self assert: marked class equals: GtPdfiMarkedContentBlock.
	self assert: marked isClosed not.
	save := marked nodes first.
	self assert: save class equals: GtPdfiSaveBlock.
	self assert: save closer equals: (contents operations at: 4).
	self assert: save nodes asArray equals: {contents operations at: 3}.
	self assert: contents findings isEmpty.
	self
		assert: (contents document findingsOfClass: GtPdfiUnbalancedBlockFinding)
				isEmpty.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> leftoverOperands [
	<gtExample>
	| contents finding |
	contents := self f2WithContent: '1 0 0 rg 20 20'.
	self assert: contents operationNames equals: #('rg').
	self assert: contents findings size equals: 1.
	finding := contents findings first.
	self assert: finding class equals: GtPdfiContentSyntaxFinding.
	self assert: finding subject equals: contents.
	self assert: finding range start equals: 9.
	^finding
]

{ #category : 'examples' }
GtPdfiContentExamples >> markedContentLeftOpen [
	<gtExample>
	| contents finding |
	contents := self f2WithContent: 'q /P <<>> BDC Q'.
	self assert: contents operationNames equals: #('q' 'BDC' 'Q').
	self assert: contents findings size equals: 1.
	finding := contents findings first.
	self assert: finding subject equals: (contents operations at: 2).
	self assert: finding description
		equals: '1 unbalanced block operations: BDC (operation 1) is not closed'.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> missingXObject [
	<gtExample>
	| contents do |
	contents := self f2WithContent: 'q /X9 Do Q'.
	do := contents operations at: 2.
	self assert: contents formInvocations isEmpty.
	self assert: contents findings size equals: 1.
	self assert: contents findings first class
		equals: GtPdfiUnresolvedResourceFinding.
	self assert: contents findings first subject equals: do.
	self assert: contents reportedOperatorNames equals: #('q' 'Q').
	^contents findings first
]

{ #category : 'examples' }
GtPdfiContentExamples >> mixedWidthCodespace [
	<gtExample>
	| cmap codespace |
	cmap := GtPdfiDecodedStream
				bytes: '/CIDInit /ProcSet findresource begin 12 dict begin begincmap
/CMapName /Mixed def
2 begincodespacerange
<20> <7F>
<0000> <1FFF>
endcodespacerange
endcmap end end'
						asByteArray
				name: 'mixed-width CMap'.
	codespace := GtPdfiCodespace fromCMap: cmap.
	self assert: codespace ranges size equals: 2.
	self assert: codespace codeLengths asArray equals: #(1 2).
	self assert: (codespace codesOf: #[16r41 16r00 16r41 16r12 16r34 16rFF])
		equals: 
			{#[16r41].
			#[16r00 16r41].
			#[16r12 16r34].
			#[16rFF]}.
	^codespace
]

{ #category : 'examples' }
GtPdfiContentExamples >> nestedTextObjects [
	"PDF 32000-1 §9.4.1: text objects shall not be nested"
	<gtExample>
	| contents finding |
	contents := self f2WithContent: 'BT BT ET ET'.
	self assert: contents operationNames equals: #('BT' 'BT' 'ET' 'ET').
	self assert: contents findings size equals: 1.
	finding := contents findings first.
	self assert: finding class equals: GtPdfiUnbalancedBlockFinding.
	self assert: finding subject equals: (contents operations at: 2).
	self assert: finding description
		equals: '1 unbalanced block operations: BT (operation 1) opens inside an open BT'.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> operationAcrossStreams [
	<gtExample>
	| document contents operation |
	document := self
				fixture: 'f3-incremental-update'
				object: 4
				withContent: '0.5 g 7'.
	contents := document pages first contents.
	self assert: contents operationNames equals: #('g' 'g' 're' 'f').
	operation := contents operations at: 2.
	self assert: operation operands size equals: 2.
	self assert: operation range source
		equals: (document table resolve: 4) value decoded.
	self assert: operation range start equals: 6.
	self assert: operation range stop
		equals: (document table resolve: 4) value decoded size.
	self assert: contents findings isEmpty.
	^operation
]

{ #category : 'examples' }
GtPdfiContentExamples >> operatorVocabulary [
	<gtExample>
	| vocabulary |
	vocabulary := GtPdfiOperator vocabulary.
	self assert: vocabulary size equals: 71.
	self assert: (vocabulary at: 'b') fills.
	self assert: (vocabulary at: 'b') strokes.
	self assert: (vocabulary at: 'b') closes.
	self assert: (vocabulary at: 'f*') evenOdd.
	self assert: (vocabulary at: 'W*') evenOdd.
	self assert: (vocabulary at: 'W') evenOdd not.
	self assert: (vocabulary at: 'n') fills not.
	self assert: (vocabulary at: 'SC') stroking.
	self assert: (vocabulary at: 'scn') stroking not.
	self assert: (vocabulary at: 'q') familyName
		equals: 'special graphics state'.
	self assert: (vocabulary at: 'BI') familyName equals: 'inline image'.
	self assert: (vocabulary includesKey: 'R') not.
	^vocabulary
]

{ #category : 'examples' }
GtPdfiContentExamples >> restoreWithoutSave [
	<gtExample>
	| contents restore |
	contents := self f2WithContent: '2 w Q'.
	restore := contents operations at: 2.
	self assert: contents nodes asArray equals: contents operations asArray.
	self assert: contents findings size equals: 1.
	self assert: contents findings first class
		equals: GtPdfiUnbalancedBlockFinding.
	self assert: contents findings first subject equals: restore.
	self assert: restore stateAfter lineWidth equals: 2.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> selfInvokingForm [
	<gtExample>
	| document contents depth findings |
	document := self
				fixture: 'f5-form-and-widget'
				object: 6
				withContent: '/Fm1 Do'.
	contents := document pages first contents.
	depth := 0.
	[contents formInvocations notEmpty] whileTrue: 
			[contents := contents formInvocations first contents.
			depth := depth + 1].
	self assert: depth equals: 10.
	self assert: contents depth equals: 10.
	findings := document findingsOfClass: GtPdfiUnsupportedFeatureFinding.
	self assert: findings size equals: 1.
	self assert: findings first subject equals: contents operations first.
	^findings first
]

{ #category : 'examples' }
GtPdfiContentExamples >> showBeforeAnyFont [
	<gtExample>
	| contents |
	contents := self f2WithContent: 'BT (ab) Tj (c) Tj /F9 10 Tf (d) Tj ET'.
	self assert: contents findings size equals: 1.
	self assert: contents findings first class
		equals: GtPdfiUnresolvedResourceFinding.
	self assert: contents findings first subject equals: contents.
	self assert: (contents operations at: 2) stateAfter isApproximate.
	self assert: (contents operations at: 5) stateAfter font isMissing.
	^contents findings first
]

{ #category : 'examples' }
GtPdfiContentExamples >> unbalancedClosersWithinTheirKinds [
	<gtExample>
	| contents finding |
	contents := self f2WithContent: '/P <<>> BDC q EMC Q Q EMC'.
	self assert: contents operationNames
		equals: #('BDC' 'q' 'EMC' 'Q' 'Q' 'EMC').
	self assert: contents findings size equals: 1.
	finding := contents findings first.
	self assert: finding class equals: GtPdfiUnbalancedBlockFinding.
	self assert: finding subject equals: (contents operations at: 5).
	self assert: finding description
		equals: '2 unbalanced block operations: Q (operation 4) has no open q to close; EMC (operation 5) has no open BMC or BDC to close'.
	^contents
]

{ #category : 'examples' }
GtPdfiContentExamples >> unknownOperator [
	<gtExample>
	| contents operation |
	contents := self f2WithContent: '1 0 R xyz'.
	operation := contents operations first.
	self assert: contents operationNames equals: #('R' 'xyz').
	self assert: operation operator class equals: GtPdfiUnknownOperator.
	self assert: operation operands size equals: 2.
	self assert: contents reportedOperatorNames isEmpty.
	self assert: contents findings isEmpty.
	^operation
]
