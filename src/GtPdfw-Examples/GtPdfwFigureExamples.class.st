"
I show figures drawn from Bloc elements: raster capture, failures and the figure cache.
"
Class {
	#name : 'GtPdfwFigureExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'examples' }
GtPdfwFigureExamples >> damagedCacheEntryIsAMiss [
	"WRITER.md §W11.7: a truncated cache entry (an image that died while writing it) is a miss and is deleted; a stored entry leaves no part file"
	<gtExample>
	| cache key file |
	cache := self figureCacheDirectory.
	key := MD5 hashMessage: 'damaged entry example' asByteArray.
	cache store: {self rasterFigureOfRedElement -> 'A red element'} at: key.
	file := cache directory / (key hex , '.ston').
	self assert: file exists.
	self assert: (cache directory / (key hex , '.ston.part')) exists not.
	file ensureDelete.
	file
		writeStreamDo: [:aStream | aStream nextPutAll: '[{''caption'':''A re'].
	self assert: (cache
				captionedFiguresAt: key
				ifPresent: [:each | #present]
				ifAbsent: [#absent])
		equals: #absent.
	self assert: file exists not.
	^cache
]

{ #category : 'examples' }
GtPdfwFigureExamples >> failedFigure [
	"WRITER.md §W11.7: an error while settling or drawing gives a failed figure and GtPdfwFigureFailed"
	<gtExample>
	| figure |
	figure := GtPdfwElementFigureBuilder
				element: Object new
				width: 600
				policy: GtPdfwRasterFigures new.
	self assert: figure isFailed.
	self assert: figure isCacheable not.
	self assert: (figure problems collect: [:each | each class]) asArray
		equals: {GtPdfwFigureFailed}.
	self
		assert: ((figure blocksWithCaption: #() style: GtPdfwStyle default) first
				text beginsWith: 'Figure failed: ').
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> figureCacheDirectory [
	<gtExample>
	| directory |
	directory := FileLocator temp / 'gtpdfw' / 'figure-cache-example'.
	directory ensureDeleteAll.
	^GtPdfwFigureCache directory: directory
]

{ #category : 'examples' }
GtPdfwFigureExamples >> figureCacheRoundTrip [
	"WRITER.md §W11.7: a raster figure comes back from the cache with its samples, size and caption"
	<gtExample>
	| cache figure key found |
	cache := self figureCacheDirectory.
	figure := self rasterFigureOfRedElement.
	key := MD5 hashMessage: 'figure cache example' asByteArray.
	cache store: {figure -> 'A red element'} at: key.
	found := cache
				captionedFiguresAt: key
				ifPresent: [:each | each]
				ifAbsent: [#()].
	self assert: found size equals: 1.
	self assert: found first value equals: 'A red element'.
	self assert: found first key picture samples equals: figure picture samples.
	self assert: found first key picture identity
		equals: figure picture identity.
	self assert: found first key naturalSize equals: figure naturalSize.
	self assert: (cache
				captionedFiguresAt: (MD5 hashMessage: 'absent' asByteArray)
				ifPresent: [:each | #present]
				ifAbsent: [#absent])
		equals: #absent.
	^cache
]

{ #category : 'examples' }
GtPdfwFigureExamples >> figureOfAnElementWithAHandledError [
	"WRITER.md §W11.7: outside examples Bloc handles an element's error itself and draws a gray box; an error kept by an element's error handler makes the figure failed, not a figure of the gray box. The reason is the error's description, whose form differs between images"
	<gtExample>
	| child parent figure |
	child := BlElement new size: 100 @ 50.
	child errorHandler registerError: ((BlHandledError new)
				error: (Error new messageText: 'drawing failed');
				element: child;
				errorHandler: child errorHandler;
				yourself).
	parent := (BlElement new)
				background: Color yellow;
				size: 200 @ 100;
				addChild: child;
				yourself.
	figure := GtPdfwElementFigureBuilder
				element: parent
				width: 600
				policy: GtPdfwVectorFigures new.
	self assert: figure isFailed.
	self assert: figure isCacheable not.
	self assert: (figure reason includesSubstring: 'drawing failed').
	self assert: (figure problems collect: [:each | each class]) asArray
		equals: {GtPdfwFigureFailed}.
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> figureOfAnElementWithoutFigures [
	"WRITER.md §W11.7: with GtPdfwNoFigures an element gives a failed figure that says figures are not exported"
	<gtExample>
	| figure |
	figure := GtPdfwElementFigureBuilder
				element: BlElement new
				width: 600
				policy: GtPdfwNoFigures new.
	self assert: figure isFailed.
	self assert: figure reason equals: 'figures are not exported'.
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> figureProblemsOfOneSnippetForTwoReasons [
	"WRITER.md §W12: two raster fallbacks of one snippet for two features, or two failures for two reasons, are two problems; the same one twice is one problem counted twice"
	<gtExample>
	| summary problems |
	summary := GtPdfwNoOrigin new summary.
	problems := GtPdfwProblemList new.
	#('a box shadow' 'a gradient' 'a box shadow') do: 
			[:each |
			problems add: ((GtPdfwFigureRasterFallback ofElementFeature: each)
						withFigureSubject: 'uid-1'
						originSummary: summary)].
	#('drawing failed' 'layout failed') do: 
			[:each |
			problems
				add: (GtPdfwFigureFailed subject: 'uid-1' reason: each originSummary: summary)].
	self assert: (problems asArray collect: [:each | each description])
		equals: #('The figure of uid-1 is drawn as a raster image because of a box shadow (2 times)' 'The figure of uid-1 is drawn as a raster image because of a gradient' 'The figure of uid-1 failed: drawing failed' 'The figure of uid-1 failed: layout failed').
	^problems
]

{ #category : 'examples' }
GtPdfwFigureExamples >> fixtureLabelValue [
	"The value a labelled example annotation of the fixtures shows"
	<gtExample>
	^6 * 7
]

{ #category : 'examples' }
GtPdfwFigureExamples >> nestedElement [
	"A clipping parent with a rotated, clipping child that holds a moved grandchild"
	<gtExample>
	^(BlElement new)
		size: 200 @ 100;
		background: Color white;
		clipChildren: true;
		addChild: ((BlElement new)
					size: 80 @ 40;
					relocate: 20 @ 20;
					background: Color red;
					transformDo: [:aTransform | aTransform rotateBy: 30];
					clipChildren: true;
					addChild: ((BlElement new)
								size: 100 @ 100;
								relocate: 10 @ 10;
								background: Color green;
								yourself);
					yourself);
		yourself
]

{ #category : 'examples' }
GtPdfwFigureExamples >> rasterFallbackOfAMissingGlyph [
	"WRITER.md §W11.8: a text run with glyph 0 would show .notdef with no character to report, so the whole figure is raster and the problem names the reason"
	<gtExample>
	| figure |
	figure := GtPdfwElementFigureBuilder
				element: self textElementWithAMissingGlyph
				width: 600
				policy: GtPdfwVectorFigures new.
	self assert: figure isVector not.
	self assert: (figure problems collect: [:each | each class]) asArray
		equals: {GtPdfwFigureRasterFallback}.
	self assert: figure problems first feature
		equals: 'a glyph its font does not have'.
	self
		assert: (GtPdfwElementFigureBuilder
				element: self textElement
				width: 600
				policy: GtPdfwVectorFigures new) isVector.
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> rasterFallbackOfShadow [
	"WRITER.md §W11.8: a box shadow makes the whole figure raster, with the problem naming it (EXPECTED-FACTS W8.1)"
	<gtExample>
	| figure |
	figure := GtPdfwElementFigureBuilder
				element: self shadowElement
				width: 600
				policy: GtPdfwVectorFigures new.
	self assert: figure isVector not.
	self assert: figure isFailed not.
	self assert: (figure problems collect: [:each | each class]) asArray
		equals: {GtPdfwFigureRasterFallback}.
	self assert: figure problems first feature equals: 'a box shadow'.
	self assert: figure problems first description
		equals: 'The figure of an element is drawn as a raster image because of a box shadow'.
	self assert: figure isCacheable.
	self assert: figure picture width @ figure picture height equals: 260 @ 160.
	self assert: figure picture width
		equals: (figure naturalSize x / (GtPdfwPageTemplate a4 frameWidth / 600)
				* 2) ceiling.
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> rasterFigureOfRedElement [
	"WRITER.md §W14.3 (W7): 400 × 200 pixels, red at the centre, 200 × frame width / 600 points wide"
	<gtExample>
	| figure picture centre |
	figure := GtPdfwElementFigureBuilder
				element: self redElement
				width: 600
				policy: GtPdfwRasterFigures new.
	picture := figure picture.
	self assert: picture width equals: 400.
	self assert: picture height equals: 200.
	centre := (100 * 400 + 200) * 3.
	self assert: (picture samples copyFrom: centre + 1 to: centre + 3) asArray
		equals: #(255 0 0).
	self assert: figure naturalSize
		equals: (GtPdfwPageTemplate a4 frameWidth * 200 / 600)
				@ (GtPdfwPageTemplate a4 frameWidth * 100 / 600).
	self assert: figure problems isEmpty.
	self assert: figure isCacheable.
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> rasterFigureOnPage [
	"The raster figure as a figure block of a flow document; the oracle passes"
	<gtExample>
	| figure document execution |
	figure := self rasterFigureOfRedElement.
	document := GtPdfwFlowDocument new.
	document chapter: 'Figure'
		do: 
			[:flow |
			flow
				figure: figure picture
				size: figure naturalSize
				caption: 'A red element'].
	execution := document execution.
	GtPdfwOracle assertedCheckOf: execution.
	self assert: execution pageCount equals: 1.
	^execution
]

{ #category : 'examples' }
GtPdfwFigureExamples >> recordingOfShadowElement [
	"The recording canvas after drawing the shadow element: its commands and the box shadow it could not record"
	<gtExample>
	| element canvas |
	element := self settled: self shadowElement.
	canvas := GtPdfwVectorFigures new recordingOf: element
				bounds: element boundsInLocal.
	self assert: canvas fallbackFeatures asArray equals: #('a box shadow').
	self assert: (canvas commands collect: [:each | each description]) asArray
		equals: #('fill rect 0 0 100 50 rgb 1 1 1').
	^canvas
]

{ #category : 'examples' }
GtPdfwFigureExamples >> redElement [
	<gtExample>
	^(BlElement new)
		background: Color red;
		size: 200 @ 100;
		yourself
]

{ #category : 'support' }
GtPdfwFigureExamples >> settled: anElement [
	"A figure builder lays the element out in a space 600 pixels wide before it draws it; the figure it answers is not needed here"
	GtPdfwElementFigureBuilder
		element: anElement
		width: 600
		policy: GtPdfwRasterFigures new.
	^anElement
]

{ #category : 'examples' }
GtPdfwFigureExamples >> shadowElement [
	<gtExample>
	^(BlElement new)
		size: 100 @ 50;
		background: Color white;
		effect: (BlGaussianShadowEffect
					color: Color black
					width: 5
					offset: 2 @ 2);
		yourself
]

{ #category : 'examples' }
GtPdfwFigureExamples >> textElement [
	"WRITER.md §W11.8: elements in examples set the font name, the default family is a system font"
	<gtExample>
	^BlTextElement new text: (('Hello, PDF' asRopedText)
				fontName: 'Source Sans Pro';
				fontSize: 20;
				yourself)
]

{ #category : 'examples' }
GtPdfwFigureExamples >> textElementWithAMissingGlyph [
	"A text element with a private-use character, which Source Sans Pro has no glyph for"
	<gtExample>
	^BlTextElement new
		text: ((('a' , (String with: (Character value: 16rE000)) , 'b') asRopedText)
				fontName: 'Source Sans Pro';
				fontSize: 20;
				yourself)
]

{ #category : 'examples' }
GtPdfwFigureExamples >> translucentElement [
	<gtExample>
	^(BlElement new)
		size: 100 @ 50;
		background: (Color blue alpha: 0.5);
		yourself
]

{ #category : 'examples' }
GtPdfwFigureExamples >> vectorFigureCacheRoundTrip [
	"WRITER.md §W11.7: a vector figure comes back from the cache as the same commands, without origins, and writes the same bytes"
	<gtExample>
	| cache figure key found bytesOf cachedBytes |
	cache := self figureCacheDirectory.
	figure := self vectorFigureOfTextElement.
	key := MD5 hashMessage: 'vector figure cache example' asByteArray.
	cache store: {figure -> 'A text element'} at: key.
	found := (cache
				captionedFiguresAt: key
				ifPresent: [:each | each]
				ifAbsent: [#()]) first.
	self assert: found value equals: 'A text element'.
	self assert: found key isVector.
	self assert: found key naturalSize equals: figure naturalSize.
	self
		assert: (found key picture commands collect: [:each | each origin class])
				asSet asArray
		equals: {GtPdfwNoOrigin}.
	bytesOf :=
			[:aFigure |
			| document |
			document := GtPdfwFlowDocument new.
			document chapter: 'Cached'
				do: 
					[:flow |
					flow
						figure: aFigure picture
						size: aFigure naturalSize
						caption: ''].
			document pdfBytes].
	cachedBytes := bytesOf value: found key.
	self assert: cachedBytes equals: (bytesOf value: figure).
	self assert: (GtPdfwOracle check: cachedBytes pageCount: 1) isSuccess.
	^found key
]

{ #category : 'examples' }
GtPdfwFigureExamples >> vectorFigureOfNestedElement [
	"WRITER.md §W14.3 (W8): transformations and clips become nested groups, closed in order"
	<gtExample>
	| figure |
	figure := GtPdfwElementFigureBuilder
				element: self nestedElement
				width: 600
				policy: GtPdfwVectorFigures new.
	self assert: figure isVector.
	self assert: figure problems isEmpty.
	self assert: (figure picture commands collect: [:each | each description])
				asArray
		equals: #('group matrix 0.8031 0 0 -0.8031 0 80.315' 'fill rect 0 0 200 100 rgb 1 1 1' 'group matrix 1 0 0 1 0 0 clip rect 0 0 200 100' 'group matrix 0.866 0.5 -0.5 0.866 35.359 2.6795' 'fill rect 0 0 80 40 rgb 1 0 0' 'group matrix 1 0 0 1 0 0 clip rect 0 0 80 40' 'group matrix 1 0 0 1 10 10' 'fill rect 0 0 100 100 rgb 0 1 0' 'end group' 'end group' 'end group' 'end group' 'end group').
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> vectorFigureOfTextElement [
	"WRITER.md §W14.3 (W8): the text becomes a text command whose glyph ids are those of the GT face (EXPECTED-FACTS W8.1)"
	<gtExample>
	| figure text |
	figure := GtPdfwElementFigureBuilder
				element: self textElement
				width: 600
				policy: GtPdfwVectorFigures new.
	self assert: figure isVector.
	self assert: figure problems isEmpty.
	text := figure picture commands detect: [:each | each glyphTexts notEmpty].
	self assert: text glyphRun glyphs
		equals: (GtPdfwFonts sansRegular glyphRunFor: 'Hello, PDF' size: 20) glyphs.
	self assert: text glyphRun glyphs asArray
		equals: #(9 32 39 39 42 1103 1 17 5 7).
	self assert: text glyphRun face equals: GtPdfwFonts sansRegular.
	self assert: text glyphRun string equals: 'Hello, PDF'.
	self assert: (figure picture commands collect: [:each | each description])
				asArray
		equals: #('group matrix 0.8031 0 0 -0.8031 0 13.6535' 'group matrix 1 0 0 1 0 0 clip rect 0 0 85.6 17' 'group matrix 1 0 0 -1 0 14' 'text "Hello, PDF" SourceSansPro-Regular 20 at -1 0' 'end group' 'end group' 'end group').
	self assert: figure picture bounds
		equals: (0 @ 0 extent: figure naturalSize).
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> vectorFigureOfTranslucentFill [
	"WRITER.md §W14.3 (W8): a translucent fill keeps its alpha, which the PDF target writes as a graphics state"
	<gtExample>
	| figure |
	figure := GtPdfwElementFigureBuilder
				element: self translucentElement
				width: 600
				policy: GtPdfwVectorFigures new.
	self assert: figure isVector.
	self assert: (figure picture commands collect: [:each | each description])
				asArray
		equals: #('group matrix 0.8031 0 0 -0.8031 0 40.1575' 'fill rect 0 0 100 50 rgb 0 0 1 alpha 0.498' 'end group').
	^figure
]

{ #category : 'examples' }
GtPdfwFigureExamples >> vectorFiguresDocument [
	"The W8 figures as figure blocks of one flow document"
	<gtExample>
	| document |
	document := GtPdfwFlowDocument new.
	document chapter: 'Vector figures'
		do: 
			[:flow |
			
			{self vectorFigureOfTextElement -> 'A text element'.
			self vectorFigureOfNestedElement -> 'Nested elements'.
			self vectorFigureOfTranslucentFill -> 'A translucent fill'.
			self rasterFallbackOfShadow -> 'A shadow'}
					do: 
						[:each |
						flow
							figure: each key picture
							size: each key naturalSize
							caption: each value]].
	^document
]

{ #category : 'examples' }
GtPdfwFigureExamples >> vectorFiguresOnPage [
	"WRITER.md §W14.3 (W8): the oracle passes, check 4 included inside the forms; a form starts from an unknown state, so its first text sets the fill alpha and colour; the bytes go to a file for the Python check"
	<gtExample>
	| execution formRecords |
	execution := self vectorFiguresDocument execution.
	GtPdfwOracle assertedCheckOf: execution.
	self assert: execution pageCount equals: 1.
	formRecords := execution records first formRecords.
	self assert: formRecords size equals: 3.
	self
		assert: (formRecords first commandRecords
				collect: [:each | each operators asArray]) asArray
		equals: #(#('q' 'cm') #('q' 're' 'W' 'n') #('q' 'cm') #('gs' 'rg' 'BT' 'Tf' 'Tm' 'Tj' 'ET') #('Q') #('Q') #('Q')).
	self assert: formRecords third commandRecords second operators asArray
		equals: #('gs' 'rg' 're' 'f').
	(FileLocator temp / 'gtpdfw' / 'w8-figures.pdf')
		ensureDelete;
		binaryWriteStreamDo: [:aStream | aStream nextPutAll: execution bytes].
	^execution
]

{ #category : 'examples' }
GtPdfwFigureExamples >> vectorFiguresWithMutool [
	"Check 5 on the W8 figures; without mutool it is not run"
	<gtExample>
	^GtPdfwOracle
		assertedCheckWithMutoolOf: self vectorFiguresDocument execution
]
