"
I am a changed text showing operation. I match the shown characters of both operations with GtPdfiMyers on their codes and turn each run of unmatched characters into replaced, deleted and inserted character changes; I answer the areas of the changed glyphs and a text difference of A and B.
"
Class {
	#name : 'GtPdfiChangedTextShowingOperation',
	#superclass : 'GtPdfiChangedOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'areas' }
GtPdfiChangedTextShowingOperation >> changedGlyphAreaInA [
	^self changedGlyphsInA inject: GtPdfiNoArea new
		into: [:area :each | area union: each area]
]

{ #category : 'areas' }
GtPdfiChangedTextShowingOperation >> changedGlyphAreaInB [
	^self changedGlyphsInB inject: GtPdfiNoArea new
		into: [:area :each | area union: each area]
]

{ #category : 'views' }
GtPdfiChangedTextShowingOperation >> changedGlyphsElement [
	^self sideBySideElementOf: self changedGlyphsInA and: self changedGlyphsInB
]

{ #category : 'diff' }
GtPdfiChangedTextShowingOperation >> changedGlyphsInA [
	^self characterChanges collect: [:each | each characterA glyph]
]

{ #category : 'diff' }
GtPdfiChangedTextShowingOperation >> changedGlyphsInB [
	^self characterChanges collect: [:each | each characterB glyph]
]

{ #category : 'diff' }
GtPdfiChangedTextShowingOperation >> changesOfRun: someCharacters and: otherCharacters [
	"INSTRUCTIONS §14.5: the k-th deleted with the k-th inserted character are replaced, then the deleted, then the inserted ones left over"
	| paired |
	paired := someCharacters size min: otherCharacters size.
	^((1 to: paired) collect: 
			[:each |
			GtPdfiReplacedCharacterChange from: (someCharacters at: each)
				to: (otherCharacters at: each)])
		, ((someCharacters allButFirst: paired)
				collect: [:each | GtPdfiDeletedCharacterChange character: each])
			, ((otherCharacters allButFirst: paired)
					collect: [:each | GtPdfiInsertedCharacterChange character: each])
]

{ #category : 'diff' }
GtPdfiChangedTextShowingOperation >> characterChanges [
	"INSTRUCTIONS §14.5: Myers on the codes; the characters between two same steps form one run"
	| charactersA charactersB changes previous otherPrevious |
	charactersA := operationA shownCharacters.
	charactersB := operationB shownCharacters.
	changes := OrderedCollection new.
	previous := 0.
	otherPrevious := 0.
	(GtPdfiMyers from: (charactersA collect: [:each | each codeHex])
		to: (charactersB collect: [:each | each codeHex])) matchedPairs
		do: 
			[:each |
			changes addAll: (self
						changesOfRun: (charactersA copyFrom: previous + 1 to: each key - 1)
						and: (charactersB copyFrom: otherPrevious + 1 to: each value - 1)).
			previous := each key.
			otherPrevious := each value].
	changes addAll: (self changesOfRun: (charactersA allButFirst: previous)
				and: (charactersB allButFirst: otherPrevious)).
	^changes asArray
]

{ #category : 'views' }
GtPdfiChangedTextShowingOperation >> gtChangedGlyphsFor: aView [
	<gtView>
	^(aView explicit)
		title: 'Changed glyphs';
		question: 'Which glyphs of the shown text changed, on page A and on page B?';
		priority: 6;
		stencil: [self changedGlyphsElement]
]

{ #category : 'views' }
GtPdfiChangedTextShowingOperation >> gtTextDifferenceFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Text difference';
		question: 'Which characters of the shown text were replaced, deleted or inserted?';
		priority: 5;
		text: [self textDifferenceText]
]

{ #category : 'testing' }
GtPdfiChangedTextShowingOperation >> hasChangedGlyphs [
	^true
]

{ #category : 'printing' }
GtPdfiChangedTextShowingOperation >> textChangeDescriptions [
	^Array with: (GtPdfiViewSupport oneLine: operationA text) , ' -> '
				, (GtPdfiViewSupport oneLine: operationB text)
]

{ #category : 'views' }
GtPdfiChangedTextShowingOperation >> textDifferenceText [
	| textA textB changes text |
	textA := GtPdfiViewSupport oneLine: operationA text.
	textB := GtPdfiViewSupport oneLine: operationB text.
	changes := self characterChanges.
	text := (String streamContents: 
					[:stream |
					stream
						nextPutAll: 'A  ';
						nextPutAll: textA;
						cr;
						nextPutAll: 'B  ';
						nextPutAll: textB;
						cr;
						cr.
					changes do: [:each | stream nextPutAll: each rowDescription]
						separatedBy: [stream cr]])
				asRopedText glamorousCodeFont.
	changes do: 
			[:each |
			each
				highlightIn: text
				offsetA: 3
				offsetB: textA size + 7].
	^text
]
