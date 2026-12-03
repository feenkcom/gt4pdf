"
I hold examples of the attribution of rendered units to content operations on fixture pages built from their stored dumps: the owner of every unit in order, also in form and annotation appearances, the areas of owners and glyph units, point queries, and that the fixtures f1 to f10 are fully attributed.
"
Class {
	#name : 'GtPdfiAttributionExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'private' }
GtPdfiAttributionExamples >> assert: aSourceRendering owners: anArray [
	"anArray holds, for every actual unit in emission order, its kind name -> its owner"
	self
		assert: (aSourceRendering matches
				collect: [:each | each actual kind name -> each owner]) asArray
		equals: anArray.
	self assert: aSourceRendering attribution unattributed isEmpty.
	self assert: aSourceRendering attribution unrendered isEmpty.
	self assert: aSourceRendering findings isEmpty
]

{ #category : 'private' }
GtPdfiAttributionExamples >> documents [
	^GtPdfiDocumentExamples new
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f10Rendering [
	"EXPECTED-FACTS: the second inline image is a mask (/IM true)"
	<gtExample>
	| rendering contents |
	rendering := self documents f10Document pages first rendering.
	contents := rendering page contents.
	self assert: rendering sourceRenderings first
		owners: 
			{'image' -> (self operation: 2 of: contents named: 'BI').
			'imageMask' -> (self operation: 7 of: contents named: 'BI')}.
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f12Rendering [
	<gtExample>
	| rendering contents tj tjArray text |
	rendering := (GtPdfiFixtures document: 'f12-ligatures') pages first
				rendering.
	contents := rendering page contents.
	tj := self operation: 3 of: contents named: 'Tj'.
	tjArray := self operation: 5 of: contents named: 'TJ'.
	self assert: rendering sourceRenderings first
		owners: (Array new: 5 withAll: 'glyph:fill' -> tj)
				, (Array new: 3 withAll: 'glyph:fill' -> tjArray).
	text := rendering sourceRenderings first sourceDump events first text.
	self assert: text equals: 'officeflow'.
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f15Rendering [
	<gtExample>
	| document rendering contents op |
	document := GtPdfiFixtures document: 'f15-render-modes'.
	rendering := document pages first rendering.
	contents := rendering page contents.
	op := [:index :name | self operation: index of: contents named: name].
	self assert: rendering sourceRenderings first
		owners: 
			{'glyph:fill' -> (op value: 4 value: 'Tj').
			'glyph:fill' -> (op value: 4 value: 'Tj').
			'glyph:fill' -> (op value: 5 value: 'Tj').
			'glyph:stroke' -> (op value: 4 value: 'Tj').
			'glyph:stroke' -> (op value: 4 value: 'Tj').
			'glyph:stroke' -> (op value: 5 value: 'Tj').
			'glyph:fill' -> (op value: 7 value: 'Tj').
			'glyph:stroke' -> (op value: 7 value: 'Tj').
			'glyph:fill' -> (op value: 14 value: 'Tj').
			'glyph:stroke' -> (op value: 16 value: 'Tj').
			'glyph:fill' -> (op value: 18 value: 'Tj').
			'glyph:fill' -> (op value: 25 value: 'Tj').
			'glyph:stroke' -> (op value: 25 value: 'Tj').
			'glyph:clip' -> (op value: 25 value: 'Tj').
			'glyph:fill' -> (op value: 27 value: 'Tj').
			'glyph:stroke' -> (op value: 27 value: 'Tj').
			'glyph:clip' -> (op value: 27 value: 'Tj').
			'fillPath' -> (op value: 30 value: 'f').
			'popClip' -> (op value: 31 value: 'Q').
			'popClip' -> (op value: 31 value: 'Q').
			'glyph:invisible' -> (op value: 36 value: 'Tj')}.
	self
		assert: (document findingsOfClass: GtPdfiUnsupportedFeatureFinding) isEmpty.
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f16Rendering [
	<gtExample>
	| rendering contents owners |
	rendering := (GtPdfiFixtures document: 'f16-literal-eols') pages first
				rendering.
	contents := rendering page contents.
	self assert: (contents operations at: 4) shownStrings first bytes
		equals: #[97 13 10 98].
	owners := OrderedCollection new.
	#(3 4 5 3 7 3 9 2) pairsDo: 
			[:index :count |
			count timesRepeat: 
					[owners
						add: 'glyph:fill' -> (self operation: index of: contents named: 'Tj')]].
	self assert: rendering sourceRenderings first owners: owners asArray.
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f17SquareRendering [
	<gtExample>
	| sourceRendering appearance |
	sourceRendering := (GtPdfiFixtures document: 'f17-direct-annotations')
				pages first
				rendering sourceRenderings
				second.
	self assert: sourceRendering rendered annotsIndex equals: 1.
	self assert: sourceRendering rendered subtype equals: 'Square'.
	appearance := sourceRendering rendered appearanceContents first.
	self assert: sourceRendering
		owners: 
			{'clipPath' -> appearance.
			'strokePath' -> (self operation: 3 of: appearance named: 'S').
			'popClip' -> appearance}.
	^sourceRendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f1Rendering [
	<gtExample>
	| rendering |
	rendering := self documents f1Document pages first rendering.
	self assert: rendering sourceRenderings size equals: 1.
	self assert: rendering sourceRenderings first expectedUnits isEmpty.
	self assert: rendering sourceRenderings first actualUnits isEmpty.
	self assert: rendering sourceRenderings first owners: #().
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f2GlyphUnitArea [
	"INSTRUCTIONS §7.7: f2's H (trm [12 0 0 -12 20 50], advance 0.722) covers [20, 40.4, 28.664, 52.4]"
	<gtExample>
	| unit area |
	unit := self f2Rendering sourceRenderings first actualUnits third.
	self assert: unit glyph character equals: $H.
	area := unit area.
	self assert: area rects size equals: 1.
	area rects first asArray with: #(20 40.4 28.664 52.4)
		do: [:actual :expected | self assert: (actual - expected) abs < 0.001].
	^area
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f2OwnerArea [
	"INSTRUCTIONS §7.7: the area of b is the union of its fillPath and strokePath bboxes"
	<gtExample>
	| rendering area |
	rendering := self f2Rendering.
	area := rendering areaOf: (rendering page contents operations at: 6).
	self assert: area rects size equals: 2.
	self assert: area bounds asArray equals: #(20 130 120 180).
	self
		assert: (rendering areaOf: (rendering page contents operations at: 1))
				isEmpty.
	^area
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f2PointQueryOnEmptyPaper [
	<gtExample>
	| query |
	query := self f2Rendering pointQueryAt: 190 @ 10.
	self assert: query owners isEmpty.
	^query
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f2PointQueryOnRectangle [
	<gtExample>
	| rendering query |
	rendering := self f2Rendering.
	query := rendering pointQueryAt: 70 @ 155.
	self assert: query owners
		equals: {rendering page contents operations at: 6}.
	^query
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f2PointQueryOnText [
	<gtExample>
	| rendering query |
	rendering := self f2Rendering.
	query := rendering pointQueryAt: 24 @ 46.
	self assert: query owners
		equals: {rendering page contents operations at: 11}.
	^query
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f2Rendering [
	<gtExample>
	| rendering contents b tj |
	rendering := self documents f2Document pages first rendering.
	contents := rendering page contents.
	b := self operation: 5 of: contents named: 'b'.
	tj := self operation: 10 of: contents named: 'Tj'.
	self assert: rendering sourceRenderings size equals: 1.
	self assert: rendering sourceRenderings first rendered equals: contents.
	self assert: rendering sourceRenderings first
		owners: 
			{'fillPath' -> b.
			'strokePath' -> b.
			'glyph:fill' -> tj.
			'glyph:fill' -> tj}.
	self assert: rendering backendName equals: 'mutool'.
	self assert: rendering backendVersion equals: '1.25.0'.
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f3Rendering [
	<gtExample>
	| rendering contents b tj f |
	rendering := self documents f3Document pages first rendering.
	contents := rendering page contents.
	b := self operation: 5 of: contents named: 'b'.
	tj := self operation: 10 of: contents named: 'Tj'.
	f := self operation: 14 of: contents named: 'f'.
	self assert: rendering sourceRenderings first
		owners: 
			{'fillPath' -> b.
			'strokePath' -> b.
			'glyph:fill' -> tj.
			'glyph:fill' -> tj.
			'fillPath' -> f}.
	self assert: (rendering areaOf: f) bounds asArray equals: #(150 20 180 50).
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f4Rendering [
	"EXPECTED-FACTS: f4's content, events and attribution are identical to f2"
	<gtExample>
	| rendering contents b tj |
	rendering := self documents f4Document pages first rendering.
	contents := rendering page contents.
	b := self operation: 5 of: contents named: 'b'.
	tj := self operation: 10 of: contents named: 'Tj'.
	self assert: rendering sourceRenderings first
		owners: 
			{'fillPath' -> b.
			'strokePath' -> b.
			'glyph:fill' -> tj.
			'glyph:fill' -> tj}.
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f5PageContentsRendering [
	"EXPECTED-FACTS: the Do owns the clip of the form and its popClip, the form's f owns the fillPath"
	<gtExample>
	| sourceRendering contents do f |
	sourceRendering := self documents f5Document pages first rendering
				sourceRenderings first.
	contents := sourceRendering rendered.
	do := self operation: 2 of: contents named: 'Do'.
	f := self
				operation: 2
				of: contents formInvocations first contents
				named: 'f'.
	self assert: sourceRendering
		owners: 
			{'clipPath' -> do.
			'fillPath' -> f.
			'popClip' -> do}.
	^sourceRendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f5WidgetRendering [
	"EXPECTED-FACTS: the appearance source owns the clip of the invocation and its popClip"
	<gtExample>
	| sourceRendering appearance s tj |
	sourceRendering := self documents f5Document pages first rendering
				sourceRenderings second.
	self assert: sourceRendering sourceDump kind equals: 'widget'.
	appearance := sourceRendering rendered appearanceContents first.
	s := self operation: 2 of: appearance named: 'S'.
	tj := self operation: 7 of: appearance named: 'Tj'.
	self assert: sourceRendering
		owners: 
			{'clipPath' -> appearance.
			'strokePath' -> s.
			'glyph:fill' -> tj.
			'glyph:fill' -> tj.
			'glyph:fill' -> tj.
			'popClip' -> appearance}.
	^sourceRendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f6Rendering [
	<gtExample>
	| rendering f |
	rendering := self documents f6Document pages first rendering.
	f := self
				operation: 2
				of: rendering page contents
				named: 'f'.
	self assert: rendering sourceRenderings first owners: {'fillPath' -> f}.
	self assert: (rendering areaOf: f) bounds asArray equals: #(10 140 60 190).
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> f9Rendering [
	<gtExample>
	| rendering f |
	rendering := self documents f9Document pages first rendering.
	f := self
				operation: 2
				of: rendering page contents
				named: 'f'.
	self assert: rendering sourceRenderings first owners: {'fillPath' -> f}.
	self assert: (rendering areaOf: f) bounds asArray equals: #(20 140 60 180).
	^rendering
]

{ #category : 'examples' }
GtPdfiAttributionExamples >> fixturesFullyAttributed [
	"INSTRUCTIONS §7.5: every fixture is fully attributed"
	<gtExample>
	| examples documents |
	examples := self documents.
	documents :=
			{examples f1Document.
			examples f2Document.
			examples f3Document.
			examples f4Document.
			examples f5Document.
			examples f6Document.
			examples f7aDocument.
			examples f7bDocument.
			examples f8aDocument.
			examples f8bDocument.
			examples f9Document.
			examples f10Document}.
	documents do: 
			[:document |
			document pages do: 
					[:page |
					page rendering sourceRenderings do: 
							[:each |
							self assert: each attribution unattributed isEmpty.
							self assert: each attribution unrendered isEmpty.
							self assert: each matches size equals: each actualUnits size]].
			
			{GtPdfiUnattributedEventsFinding.
			GtPdfiUnrenderedOperationsFinding.
			GtPdfiSynthesizedAppearanceFinding}
					do: [:each | self assert: (document findingsOfClass: each) isEmpty]].
	^documents
]

{ #category : 'private' }
GtPdfiAttributionExamples >> operation: anInteger of: aContentSource named: aString [
	"anInteger is the 0-based operation index of EXPECTED-FACTS"
	| operation |
	operation := aContentSource operations at: anInteger + 1.
	self assert: operation operator name equals: aString.
	^operation
]
