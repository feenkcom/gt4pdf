"
I hold the current colours, stroke style and font of a page being built and add commands with that state to a script. Nested builders start from my state and do not change it.
"
Class {
	#name : 'GtPdfwPageBuilder',
	#superclass : 'Object',
	#instVars : [
		'script',
		'fillColor',
		'strokeColor',
		'strokeStyle',
		'font'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPageBuilder class >> script: aScript [
	^self new
		setScript: aScript
		fillColor: Color black
		strokeColor: Color black
		strokeStyle: GtPdfwStrokeStyle default
		font: GtPdfwNoFontChoice new
]

{ #category : 'private' }
GtPdfwPageBuilder >> addGroup: aBeginGroupCommand do: aBlock [
	script add: aBeginGroupCommand.
	aBlock value: self nested.
	script add: GtPdfwEndGroupCommand new
]

{ #category : 'groups' }
GtPdfwPageBuilder >> clip: aRectangle do: aBlock [
	self
		clip: aRectangle
		rule: GtPdfwNonZeroRule new
		do: aBlock
]

{ #category : 'groups' }
GtPdfwPageBuilder >> clip: aRectangle rule: aFillRule do: aBlock [
	self
		clipTo: (GtPdfwPath rectangle: aRectangle)
		rule: aFillRule
		do: aBlock
]

{ #category : 'private' }
GtPdfwPageBuilder >> clipTo: aPath rule: aFillRule do: aBlock [
	self addGroup: (GtPdfwBeginGroupCommand transform: GtPdfwMatrix identity
				clip: (GtPdfwClip path: aPath rule: aFillRule))
		do: aBlock
]

{ #category : 'state' }
GtPdfwPageBuilder >> dash: aDash [
	strokeStyle := strokeStyle withDash: aDash
]

{ #category : 'navigation' }
GtPdfwPageBuilder >> destination: aString top: aNumber [
	script add: (GtPdfwDestinationCommand name: aString top: aNumber)
]

{ #category : 'state' }
GtPdfwPageBuilder >> fillColor: aColor [
	fillColor := aColor
]

{ #category : 'drawing' }
GtPdfwPageBuilder >> fillPath: aBlock [
	self fillPath: aBlock rule: GtPdfwNonZeroRule new
]

{ #category : 'drawing' }
GtPdfwPageBuilder >> fillPath: aBlock rule: aFillRule [
	script add: (GtPdfwFillCommand
				path: (GtPdfwPath build: aBlock)
				color: fillColor
				rule: aFillRule)
]

{ #category : 'drawing' }
GtPdfwPageBuilder >> fillRectangle: aRectangle [
	script add: (GtPdfwFillCommand
				path: (GtPdfwPath rectangle: aRectangle)
				color: fillColor
				rule: GtPdfwNonZeroRule new)
]

{ #category : 'state' }
GtPdfwPageBuilder >> font: aFace size: aNumber [
	font := GtPdfwFontChoice face: aFace size: aNumber
]

{ #category : 'drawing' }
GtPdfwPageBuilder >> form: aForm transform: aMatrix [
	script add: (GtPdfwFormCommand form: aForm transform: aMatrix)
]

{ #category : 'text' }
GtPdfwPageBuilder >> glyphRun: aGlyphRun at: aPoint [
	"Text and fills share the PDF fill colour, so text is drawn in the fill colour"
	script
		add: (GtPdfwTextCommand glyphRun: aGlyphRun at: aPoint color: fillColor)
]

{ #category : 'groups' }
GtPdfwPageBuilder >> group: aBlock [
	self addGroup: (GtPdfwBeginGroupCommand transform: GtPdfwMatrix identity
				clip: GtPdfwNoClip new)
		do: aBlock
]

{ #category : 'drawing' }
GtPdfwPageBuilder >> image: anImage in: aRectangle [
	script add: (GtPdfwImageCommand image: anImage in: aRectangle)
]

{ #category : 'state' }
GtPdfwPageBuilder >> lineCap: aLineCap [
	strokeStyle := strokeStyle withCap: aLineCap
]

{ #category : 'state' }
GtPdfwPageBuilder >> lineJoin: aLineJoin [
	strokeStyle := strokeStyle withJoin: aLineJoin
]

{ #category : 'state' }
GtPdfwPageBuilder >> lineWidth: aNumber [
	strokeStyle := strokeStyle withWidth: aNumber
]

{ #category : 'navigation' }
GtPdfwPageBuilder >> link: aRectangle toDestination: aString [
	script add: (GtPdfwLinkCommand rectangle: aRectangle
				target: (GtPdfwDestinationTarget name: aString))
]

{ #category : 'navigation' }
GtPdfwPageBuilder >> link: aRectangle toUri: aString [
	script add: (GtPdfwLinkCommand rectangle: aRectangle
				target: (GtPdfwUriTarget uri: aString))
]

{ #category : 'text' }
GtPdfwPageBuilder >> linkText: aString at: aPoint target: aLinkTarget [
	"WRITER.md §W6.5: the text, then a link over its bounds, from the baseline plus the descent to the baseline plus the ascent"
	| run |
	run := font glyphRunFor: aString.
	self glyphRun: run at: aPoint.
	script add: (GtPdfwLinkCommand rectangle: (run boundsAt: aPoint)
				target: aLinkTarget)
]

{ #category : 'text' }
GtPdfwPageBuilder >> linkText: aString at: aPoint toDestination: aName [
	self
		linkText: aString
		at: aPoint
		target: (GtPdfwDestinationTarget name: aName)
]

{ #category : 'text' }
GtPdfwPageBuilder >> linkText: aString at: aPoint toUri: aUriString [
	self
		linkText: aString
		at: aPoint
		target: (GtPdfwUriTarget uri: aUriString)
]

{ #category : 'private' }
GtPdfwPageBuilder >> nested [
	"WRITER.md §W6.5: a nested builder starts with its parent's state; its changes do not leak out"
	^GtPdfwPageBuilder new
		setScript: script
		fillColor: fillColor
		strokeColor: strokeColor
		strokeStyle: strokeStyle
		font: font
]

{ #category : 'printing' }
GtPdfwPageBuilder >> printOn: aStream [
	aStream
		nextPutAll: 'page builder of ';
		print: script
]

{ #category : 'initialization' }
GtPdfwPageBuilder >> setScript: aScript fillColor: aFillColor strokeColor: aStrokeColor strokeStyle: aStrokeStyle font: aFontChoice [
	script := aScript.
	fillColor := aFillColor.
	strokeColor := aStrokeColor.
	strokeStyle := aStrokeStyle.
	font := aFontChoice
]

{ #category : 'state' }
GtPdfwPageBuilder >> strokeColor: aColor [
	strokeColor := aColor
]

{ #category : 'drawing' }
GtPdfwPageBuilder >> strokePath: aBlock [
	script add: (GtPdfwStrokeCommand
				path: (GtPdfwPath build: aBlock)
				color: strokeColor
				style: strokeStyle)
]

{ #category : 'drawing' }
GtPdfwPageBuilder >> strokeRectangle: aRectangle [
	script add: (GtPdfwStrokeCommand
				path: (GtPdfwPath rectangle: aRectangle)
				color: strokeColor
				style: strokeStyle)
]

{ #category : 'text' }
GtPdfwPageBuilder >> text: aString at: aPoint [
	self glyphRun: (font glyphRunFor: aString) at: aPoint
]

{ #category : 'groups' }
GtPdfwPageBuilder >> transform: aMatrix do: aBlock [
	self
		addGroup: (GtPdfwBeginGroupCommand transform: aMatrix clip: GtPdfwNoClip new)
		do: aBlock
]
