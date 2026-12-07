"
I am a Sparta canvas that records what a Bloc element draws as GtPdfw commands in logical pixels, y down, and notes every feature I cannot record so that the figure can fall back to raster.
"
Class {
	#name : 'GtPdfwSpartaCanvas',
	#superclass : 'SpartaCanvas',
	#instVars : [
		'extent',
		'commands',
		'pushes',
		'fallbackFeatures',
		'defaultDrawOptions',
		'defaultStrokeOptions',
		'nativeCanvas'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'accessing' }
GtPdfwSpartaCanvas class >> drawOptions [
	^GtPdfwSpartaDrawOptions
]

{ #category : 'instance creation' }
GtPdfwSpartaCanvas class >> extent: aPoint [
	^self new setExtent: aPoint
]

{ #category : 'accessing' }
GtPdfwSpartaCanvas class >> strokeOptions [
	^GtPdfwSpartaStrokeOptions
]

{ #category : 'unsupported' }
GtPdfwSpartaCanvas >> asForm [
	^Form extent: (extent max: 1 @ 1) ceiling depth: 32
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> bitmapBuilder [
	^GtPdfwSpartaBitmapBuilder new
]

{ #category : 'private' }
GtPdfwSpartaCanvas >> circleKappa [
	"A quarter circle as one cubic curve: control points at 4/3 (sqrt 2 - 1) of the radius"
	^0.5522847498
]

{ #category : 'paths' }
GtPdfwSpartaCanvas >> circlePath: aSpartaCircle [
	^self ellipsePath: (aSpartaCircle center - aSpartaCircle radius asPoint
				corner: aSpartaCircle center + aSpartaCircle radius asPoint)
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> clipBuilder [
	^GtPdfwSpartaClipper new
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> colorOf: aColor options: aDrawOptions [
	"The paint's alpha times the draw alpha; a composition other than over is a fallback feature"
	| alpha |
	alpha := aColor alpha * aDrawOptions alpha.
	(aDrawOptions featuresForAlpha: alpha) do: [:each | self fallBack: each].
	^aColor alpha: alpha
]

{ #category : 'accessing' }
GtPdfwSpartaCanvas >> commands [
	^commands asArray
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> currentSpartaMatrix [
	| matrix |
	matrix := pushes inject: GtPdfwMatrix identity
				into: [:product :each | each matrix * product].
	^(SpartaMatrix new)
		sx: matrix a;
		shy: matrix b;
		shx: matrix c;
		sy: matrix d;
		x: matrix e;
		y: matrix f;
		yourself
]

{ #category : 'accessing' }
GtPdfwSpartaCanvas >> defaultDrawOptions [
	"Per canvas, so that compose:during: changes only this canvas"
	^defaultDrawOptions
]

{ #category : 'accessing' }
GtPdfwSpartaCanvas >> defaultStrokeOptions [
	^defaultStrokeOptions
]

{ #category : 'unsupported' }
GtPdfwSpartaCanvas >> doesNotUnderstand: aMessage [
	"Recorded first: Bloc's error handler may swallow the error"
	self fallBack: 'the canvas message #' , aMessage selector.
	^super doesNotUnderstand: aMessage
]

{ #category : 'paths' }
GtPdfwSpartaCanvas >> ellipsePath: aRectangle [
	"Four cubic curves; kappa 4/3 (sqrt 2 - 1)"
	| kappa center rx ry |
	kappa := self circleKappa.
	center := aRectangle center.
	rx := aRectangle width / 2.
	ry := aRectangle height / 2.
	^GtPdfwPath build: 
			[:aBuilder |
			aBuilder
				moveTo: (center x + rx) @ center y;
				curveTo: center x @ (center y + ry)
					via: (center x + rx) @ (center y + (kappa * ry))
					and: (center x + (kappa * rx)) @ (center y + ry);
				curveTo: (center x - rx) @ center y
					via: (center x - (kappa * rx)) @ (center y + ry)
					and: (center x - rx) @ (center y + (kappa * ry));
				curveTo: center x @ (center y - ry)
					via: (center x - rx) @ (center y - (kappa * ry))
					and: (center x - (kappa * rx)) @ (center y - ry);
				curveTo: (center x + rx) @ center y
					via: (center x + (kappa * rx)) @ (center y - ry)
					and: (center x + rx) @ (center y - (kappa * ry));
				close]
]

{ #category : 'accessing' }
GtPdfwSpartaCanvas >> extent [
	^extent
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> faceOf: aTextRun glyphs: anArray ifFound: aBlock [
	"WRITER.md §W11.8: among the GT faces of the run's family and style, those whose width equals the run's advance within 0.01, the nearest weight to the reported one (Skia may report another)"
	| typeface family weight matching |
	typeface := aTextRun font typeface.
	family := typeface familyName.
	weight := typeface fontStyle weight.
	matching := (GtPdfwFonts facesOf: family italic: typeface isItalic)
				select: 
					[:each |
					((GtPdfwGlyphRun
						glyphs: anArray
						face: each
						size: aTextRun font size) width
						- aTextRun advance) abs
						<= (1 / 100)].
	matching isEmpty
		ifTrue: 
			[^self fallBack: 'a text run in ' , family
						, ' that no GT face draws with the same advance'].
	aBlock value: (matching inject: matching first
				into: 
					[:best :each |
					(each weight - weight) abs < (best weight - weight) abs
						ifTrue: [each]
						ifFalse: [best]])
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> fallBack: aString [
	fallbackFeatures add: aString
]

{ #category : 'accessing' }
GtPdfwSpartaCanvas >> fallbackFeatures [
	^fallbackFeatures asArray
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> fill: aPath color: aColor rule: aFillRule [
	(aColor alpha > 0 and: [aPath segments notEmpty])
		ifTrue: 
			[commands
				add: (GtPdfwFillCommand path: aPath color: aColor rule: aFillRule)]
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> fillPainter [
	^GtPdfwSpartaFillPainter new
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> filterPainter [
	self fallBack: 'a filter'.
	^super filterPainter
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> flippedAt: aNumber do: aBlock [
	commands
		add: (GtPdfwBeginGroupCommand transform: (GtPdfwMatrix
						a: 1
						b: 0
						c: 0
						d: -1
						e: 0
						f: aNumber)
				clip: GtPdfwNoClip new).
	aBlock value.
	commands add: GtPdfwEndGroupCommand new
]

{ #category : 'drawing' }
GtPdfwSpartaCanvas >> flush [
	
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> fontBuilder [
	^GtPdfwSpartaFontBuilder new
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> glyphsOf: aTextRun [
	"SkiaTextRun>>glyphs: 16-bit little-endian glyph ids"
	| bytes |
	bytes := aTextRun glyphs asByteArray.
	^(1 to: bytes size - 1 by: 2)
		collect: [:index | (bytes at: index) + ((bytes at: index + 1) bitShift: 8)]
]

{ #category : 'views' }
GtPdfwSpartaCanvas >> gtCommandsFor: aView [
	<gtView>
	^(aView forward)
		title: 'Commands';
		question: 'Which commands has this canvas recorded, in logical pixels, y down?';
		priority: 10;
		object: [GtPdfwForm bounds: self bounds commands: self commands];
		view: #gtCommandsFor:
]

{ #category : 'views' }
GtPdfwSpartaCanvas >> gtFallbackFeaturesFor: aView [
	<gtView>
	^(aView list)
		title: 'Fallback features';
		question: 'Which features could this canvas not record, so that the figure is drawn as raster?';
		priority: 20;
		items: [self fallbackFeatures]
]

{ #category : 'views' }
GtPdfwSpartaCanvas >> gtPreviewFor: aView [
	<gtView>
	^(aView forward)
		title: 'Preview';
		question: 'What do the commands this canvas has recorded draw?';
		priority: 5;
		object: [GtPdfwForm bounds: self bounds commands: self commands];
		view: #gtPictureFor:
]

{ #category : 'testing' }
GtPdfwSpartaCanvas >> ifFallBack: aFallBackBlock ifVector: aVectorBlock [
	"WRITER.md §W11.8: the first unsupported feature makes the whole figure raster"
	^fallbackFeatures isEmpty
		ifTrue: [aVectorBlock value]
		ifFalse: [aFallBackBlock value: fallbackFeatures first]
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> image: anImage in: aRectangle [
	"Images are upright in PDF space: a local flip about the rectangle"
	self flippedAt: aRectangle bottom
		do: 
			[commands add: (GtPdfwImageCommand image: anImage
						in: (aRectangle left @ 0 extent: aRectangle width @ aRectangle height))]
]

{ #category : 'testing' }
GtPdfwSpartaCanvas >> isValid [
	^true
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> layerBuilder [
	^GtPdfwSpartaLayerBuilder new
]

{ #category : 'paths' }
GtPdfwSpartaCanvas >> linePath: aSpartaLine [
	^GtPdfwPath build: 
			[:aBuilder |
			aBuilder
				moveTo: aSpartaLine from;
				lineTo: aSpartaLine to]
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> maskPainter [
	self fallBack: 'a mask'.
	^SpartaMaskPainter new
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> matrixOf: aSpartaMatrix [
	"Sparta's x' = sx x + shx y + x, y' = shy x + sy y + y"
	^GtPdfwMatrix
		a: aSpartaMatrix sx
		b: aSpartaMatrix shy
		c: aSpartaMatrix shx
		d: aSpartaMatrix sy
		e: aSpartaMatrix x
		f: aSpartaMatrix y
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> paintProvider [
	^GtPdfwSpartaPaintProvider new
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> pathBuilderClass [
	^GtPdfwSpartaPathBuilder
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> pop [
	pushes removeLast groupCount
		timesRepeat: [commands add: GtPdfwEndGroupCommand new]
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> pushClip: aPath rule: aFillRule [
	"An empty path clips everything away"
	commands add: (GtPdfwBeginGroupCommand transform: GtPdfwMatrix identity
				clip: (GtPdfwClip path: (aPath segments isEmpty
								ifTrue: [GtPdfwPath rectangle: (0 @ 0 extent: 0 @ 0)]
								ifFalse: [aPath])
						rule: aFillRule)).
	pushes add: (GtPdfwSpartaPush matrix: GtPdfwMatrix identity groupCount: 1)
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> pushMatrix: aMatrix [
	aMatrix isIdentity
		ifTrue: [pushes add: (GtPdfwSpartaPush matrix: aMatrix groupCount: 0)]
		ifFalse: 
			[commands
				add: (GtPdfwBeginGroupCommand transform: aMatrix clip: GtPdfwNoClip new).
			pushes add: (GtPdfwSpartaPush matrix: aMatrix groupCount: 1)]
]

{ #category : 'paths' }
GtPdfwSpartaCanvas >> rectanglePath: aRectangle [
	"aRectangle may be a Rectangle or a BlBounds"
	^GtPdfwPath rectangle: (aRectangle left @ aRectangle top
				corner: aRectangle right @ aRectangle bottom)
]

{ #category : 'paths' }
GtPdfwSpartaCanvas >> roundedRectanglePath: aSpartaRoundedRectangle [
	"Radii limited to half the shorter side, as Sparta's shape factory does; kappa 4/3 (sqrt 2 - 1)"
	| kappa limit l t r b tl tr br bl |
	kappa := self circleKappa.
	l := aSpartaRoundedRectangle left.
	t := aSpartaRoundedRectangle top.
	r := aSpartaRoundedRectangle right.
	b := aSpartaRoundedRectangle bottom.
	limit := (r - l min: b - t) / 2.
	tl := aSpartaRoundedRectangle topLeftRadius min: limit.
	tr := aSpartaRoundedRectangle topRightRadius min: limit.
	br := aSpartaRoundedRectangle bottomRightRadius min: limit.
	bl := aSpartaRoundedRectangle bottomLeftRadius min: limit.
	^GtPdfwPath build: 
			[:aBuilder |
			aBuilder
				moveTo: (l + tl) @ t;
				lineTo: (r - tr) @ t;
				curveTo: r @ (t + tr)
					via: (r - tr + (kappa * tr)) @ t
					and: r @ (t + tr - (kappa * tr));
				lineTo: r @ (b - br);
				curveTo: (r - br) @ b
					via: r @ (b - br + (kappa * br))
					and: (r - br + (kappa * br)) @ b;
				lineTo: (l + bl) @ b;
				curveTo: l @ (b - bl)
					via: (l + bl - (kappa * bl)) @ b
					and: l @ (b - bl + (kappa * bl));
				lineTo: l @ (t + tl);
				curveTo: (l + tl) @ t
					via: l @ (t + tl - (kappa * tl))
					and: (l + tl - (kappa * tl)) @ t;
				close]
]

{ #category : 'initialization' }
GtPdfwSpartaCanvas >> setExtent: aPoint [
	"The 1×1 Skia canvas answers the native calls of editor paragraphs and SVG elements, which make the figure raster anyway"
	extent := aPoint.
	commands := OrderedCollection new.
	pushes := OrderedCollection new.
	fallbackFeatures := OrderedCollection new.
	defaultDrawOptions := GtPdfwSpartaDrawOptions new.
	defaultStrokeOptions := GtPdfwSpartaStrokeOptions new.
	nativeCanvas := Bloc preferableSpartaCanvas extent: 1 @ 1
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> shadowPainter [
	self fallBack: 'a shadow painter'.
	^super shadowPainter
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> shapeFactory [
	^GtPdfwSpartaShapeFactory new
]

{ #category : 'unsupported' }
GtPdfwSpartaCanvas >> similar: anExtent [
	self fallBack: 'a nested canvas'.
	^nativeCanvas similar: anExtent
]

{ #category : 'unsupported' }
GtPdfwSpartaCanvas >> snapshot [
	self fallBack: 'a snapshot of the canvas'.
	^nativeCanvas snapshot
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> stroke: aPath color: aColor style: aStrokeStyle [
	(aColor alpha > 0 and: [aPath segments notEmpty])
		ifTrue: 
			[commands
				add: (GtPdfwStrokeCommand path: aPath color: aColor style: aStrokeStyle)]
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> strokePainter [
	^GtPdfwSpartaStrokePainter new
]

{ #category : 'unsupported' }
GtPdfwSpartaCanvas >> surfaceCanvas [
	"WRITER.md §W11.8: editor paragraphs and SVG elements draw natively"
	self
		fallBack: 'native Skia drawing (an editor paragraph or an SVG element)'.
	^nativeCanvas surfaceCanvas
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> textPainter [
	^GtPdfwSpartaTextPainter new
]

{ #category : 'recording' }
GtPdfwSpartaCanvas >> textRun: aTextRun at: aPoint color: aColor [
	"WRITER.md §W11.8: a text command of the GT face whose width for the run's glyphs equals the run's advance; a run with glyph 0 would show .notdef with no character to name, so the figure falls back to raster"
	| glyphs |
	glyphs := self glyphsOf: aTextRun.
	(glyphs isEmpty or: [aColor alpha = 0]) ifTrue: [^self].
	(glyphs includes: 0)
		ifTrue: [^self fallBack: 'a glyph its font does not have'].
	self
		faceOf: aTextRun
		glyphs: glyphs
		ifFound: 
			[:aFace |
			self flippedAt: aPoint y
				do: 
					[commands add: (GtPdfwTextCommand
								glyphRun: (GtPdfwGlyphRun
										glyphs: glyphs
										face: aFace
										size: aTextRun font size)
								at: aPoint x @ 0
								color: aColor)]]
]

{ #category : 'builders' }
GtPdfwSpartaCanvas >> transformationBuilder [
	^GtPdfwSpartaTransformationBuilder new
]
