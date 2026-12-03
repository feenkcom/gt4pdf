"
I hold examples of the text of shown characters: /ToUnicode and encoding text maps, glyph names of /Differences, the encoding tables against text-encodings.json, the agreement of the font text with the backend text over the fixtures and the corpus, and a text diff without backend.
"
Class {
	#name : 'GtPdfiTextExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiTextExamples >> assertOperation: anIndex of: aDocument unicode: someDescriptions origins: someOrigins [
	| characters |
	characters := (aDocument pages first operations at: anIndex + 1)
				shownCharacters.
	self
		assert: (characters collect: [:each | each unicodeDescription]) asArray
		equals: someDescriptions.
	self assert: (characters collect: [:each | each textOrigin]) asArray
		equals: someOrigins
]

{ #category : 'examples' }
GtPdfiTextExamples >> corpusTextAgreement [
	"INSTRUCTIONS §7.8: over the corpus (mutool, raster scale 0) the text from the fonts equals MuPDF's wherever both exist"
	<gtExample>
	| corpus backend agreements |
	corpus := GtPdfiFileCorpus new.
	backend := GtPdfiMutoolBackend rasterScale: 0.
	backend isAvailable ifFalse: [^backend].
	agreements := corpus keys collect: 
					[:each |
					(GtPdfiDocument
						bytes: (corpus bytesOf: each)
						name: each
						backend: backend) textAgreement].
	self
		assert: (agreements inject: 0 into: [:sum :each | sum + each compared])
		equals: 7785.
	self assert: (agreements allSatisfy: [:each | each mismatches isEmpty]).
	^agreements
]

{ #category : 'support' }
GtPdfiTextExamples >> documentWithoutBackend: aName [
	^GtPdfiDocument
		bytes: (GtPdfiFixtures sourceBytes: aName)
		name: aName
		backend: GtPdfiNoBackend new
]

{ #category : 'examples' }
GtPdfiTextExamples >> f20TextMaps [
	"INSTRUCTIONS §7.8: a simple font with /ToUnicode falls back to its encoding; a Type0 font has only its CMap"
	<gtExample>
	| operations simple type0 |
	operations := self f20Texts pages first operations.
	simple := (operations at: 4) stateBefore font textMap.
	type0 := (operations at: 13) stateBefore font.
	self assert: simple printString equals: 'ToUnicode, then encoding text map'.
	self assert: simple codeTexts size equals: 224.
	self assert: type0 textMap printString equals: 'ToUnicode text map'.
	self
		assert: (type0 textMap codeTexts collect: [:each | each codeDescription])
				asArray
		equals: #('<03>' '<24>' '<44>' '<45>' '<46>').
	self assert: type0 descendant textMap codeTexts isEmpty.
	self assert: (type0 textMap textOf: #[0 71]) isPresent not.
	^simple
]

{ #category : 'examples' }
GtPdfiTextExamples >> f20Texts [
	"EXPECTED-FACTS f20: the text of every code from the fonts alone"
	<gtExample>
	| document |
	document := self documentWithoutBackend: 'f20-to-unicode'.
	self
		assertOperation: 3
		of: document
		unicode: #('U+0059' 'U+0066 U+0069' 'U+1F600' 'U+0044' 'U+005A' 'U+0046')
		origins: #('ToUnicode' 'ToUnicode' 'ToUnicode' 'WinAnsiEncoding' 'ToUnicode' 'WinAnsiEncoding').
	self
		assertOperation: 5
		of: document
		unicode: #('U+0061' 'U+0062' 'U+0063' 'U+0064')
		origins: #('ToUnicode' 'ToUnicode' 'ToUnicode' 'ToUnicode').
	self
		assertOperation: 7
		of: document
		unicode: #('U+0031' 'U+0032 U+0033' 'U+0034')
		origins: #('ToUnicode' 'ToUnicode' 'ToUnicode').
	self
		assertOperation: 9
		of: document
		unicode: #('U+00FE' 'U+00FF' 'U+0100' 'U+2019')
		origins: #('ToUnicode' 'ToUnicode' 'ToUnicode' 'WinAnsiEncoding').
	self
		assertOperation: 12
		of: document
		unicode: #('U+0020' 'U+0041' 'U+0061' 'U+0062' 'U+0063' 'U+FFFD')
		origins: #('ToUnicode' 'ToUnicode' 'ToUnicode' 'ToUnicode' 'ToUnicode' 'none').
	self assert: (document pages first operations at: 6) text equals: 'abcd'.
	^document
]

{ #category : 'examples' }
GtPdfiTextExamples >> f21SimpleFontTextMaps [
	"INSTRUCTIONS §7.8 rule 2: the number of codes with a text per font of f21"
	<gtExample>
	| maps |
	maps := #(3 6 9 12 15 17 20) collect: 
					[:each |
					(self f21Texts pages first operations at: each + 1) stateBefore font
						textMap].
	self assert: (maps collect: [:each | each codeTexts size]) asArray
		equals: #(224 220 149 222 0 0 149).
	self
		assert: (maps allSatisfy: [:each | each printString = 'encoding text map']).
	^maps
]

{ #category : 'examples' }
GtPdfiTextExamples >> f21Texts [
	"EXPECTED-FACTS f21: simple fonts without /ToUnicode"
	<gtExample>
	| document |
	document := self documentWithoutBackend: 'f21-simple-encodings'.
	self
		assertOperation: 3
		of: document
		unicode: #('U+2019' 'U+20AC' 'U+2022' 'U+0020' 'U+002D' 'U+00E9' 'U+FFFD')
		origins: #('WinAnsiEncoding' 'WinAnsiEncoding' 'WinAnsiEncoding' 'WinAnsiEncoding' 'WinAnsiEncoding' 'WinAnsiEncoding' 'none').
	self
		assertOperation: 6
		of: document
		unicode: #('U+2019' 'U+00A4' 'U+0020' 'U+00E9' 'U+203A' 'U+FFFD')
		origins: #('MacRomanEncoding' 'MacRomanEncoding' 'MacRomanEncoding' 'MacRomanEncoding' 'MacRomanEncoding' 'none').
	self
		assertOperation: 9
		of: document
		unicode: #('U+2019' 'U+2018' 'U+FB01' 'U+0141')
		origins: #('StandardEncoding' 'StandardEncoding' 'StandardEncoding' 'StandardEncoding').
	self
		assertOperation: 12
		of: document
		unicode: #('U+2019' 'U+2019' 'U+00E9' 'U+FFFD' 'U+FFFD' 'U+2019' 'U+20AC' 'U+0041')
		origins: #('Differences' 'Differences' 'Differences' 'none' 'none' 'Differences' 'Differences' 'WinAnsiEncoding').
	self
		assertOperation: 15
		of: document
		unicode: #('U+FFFD')
		origins: #('none').
	self
		assertOperation: 17
		of: document
		unicode: #('U+FFFD')
		origins: #('none').
	self
		assertOperation: 20
		of: document
		unicode: #('U+00C9' 'U+0042' 'U+2019')
		origins: #('Differences' 'StandardEncoding' 'StandardEncoding').
	^document
]

{ #category : 'examples' }
GtPdfiTextExamples >> f22DiffWithoutBackend [
	"EXPECTED-FACTS f22: the changed apostrophes are readable without a backend layer"
	<gtExample>
	| diff content change replaced |
	diff := GtPdfiDocumentDiff
				from: (self documentWithoutBackend: 'f22-apostrophe-a')
				to: (self documentWithoutBackend: 'f22-apostrophe-b').
	content := diff pageDiffs first contentDiff.
	self
		assert: (content changeCategories collect: [:each | each printString])
				asArray
		equals: #('text changed 2' 'text moved 1').
	change := content differingOperations first.
	self assert: change operationA text equals: 'l''ami'.
	self
		assert: (GtPdfiTextEncodings unicodeDescriptionOf: change operationB text)
		equals: 'U+006C U+2019 U+0061 U+006D U+0069'.
	self assert: change characterChanges size equals: 1.
	replaced := change characterChanges first.
	self assert: replaced kindName equals: 'replaced'.
	self assert: replaced characterA index equals: 2.
	self assert: replaced characterA codeHex equals: '<27>'.
	self assert: replaced characterA unicodeDescription equals: 'U+0027'.
	self assert: replaced characterB codeHex equals: '<92>'.
	self assert: replaced characterB unicodeDescription equals: 'U+2019'.
	self assert: change textDifferenceText asString lines first
		equals: 'A  l''ami'.
	^diff
]

{ #category : 'examples' }
GtPdfiTextExamples >> fixturesTextAgreement [
	"INSTRUCTIONS §7.8: over all fixtures the text from the fonts equals MuPDF's wherever both exist"
	<gtExample>
	| agreements |
	agreements := GtPdfiFixtures fixtureNames
				, GtPdfiFixtures typedFixtureNames , GtPdfiFixtures laterFixtureNames
				collect: [:each | (GtPdfiFixtures document: each) textAgreement].
	self
		assert: (agreements inject: 0 into: [:sum :each | sum + each compared])
		equals: 195.
	self assert: (agreements allSatisfy: [:each | each mismatches isEmpty]).
	^agreements
]

{ #category : 'examples' }
GtPdfiTextExamples >> glyphNames [
	"INSTRUCTIONS §7.8 rule 2: the names of /Differences"
	<gtExample>
	| codePoints |
	codePoints := #('quoteright' 'eacute.sc' 'uni2019' 'uni00e9' 'u2019' 'uniD83D' 'uni201' 'u1F600' 'f_i' 'square' '.notdef')
				collect: [:each | GtPdfiTextEncodings codePointOfName: each].
	self assert: codePoints
		equals: #(16r2019 16rE9 16r2019 16rE9 16r2019 0 0 0 0 0 0).
	^codePoints
]

{ #category : 'examples' }
GtPdfiTextExamples >> tablesEqualTextEncodingsFile [
	"INSTRUCTIONS §7.8: the literal tables of GtPdfiTextEncodings are the ones of spec/text-encodings.json"
	<gtExample>
	| file encodings names |
	file := STONJSON
				fromString: (GtPdfiFixtures specDirectory / 'text-encodings.json') contents.
	encodings := GtPdfiTextEncodings baseEncodings.
	(file at: 'encodings') keysAndValuesDo: 
			[:name :values |
			self assert: (encodings at: name)
				equals: (values
						collect: [:each | each ifNil: [0] ifNotNil: [Integer readFrom: each base: 16]])
							asArray].
	names := Dictionary new.
	(file at: 'names')
		keysAndValuesDo: [:name :value | names at: name put: (Integer readFrom: value base: 16)].
	self assert: GtPdfiTextEncodings latinNames equals: names.
	self assert: names size equals: 229.
	^encodings
]
