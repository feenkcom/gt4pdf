"
I draw the commands of a page preview on a Sparta canvas, opening a nested transform and clip for each group and replaying forms under their transform.
"
Class {
	#name : 'GtPdfwPreviewPainter',
	#superclass : 'Object',
	#instVars : [
		'canvas',
		'commands',
		'groupEnded'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPreviewPainter class >> canvas: aSpartaCanvas [
	^self new setCanvas: aSpartaCanvas
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawCommands: aCollection [
	commands := aCollection readStream.
	self drawUntilEndOfGroup
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawDestinationOverlay: aDestinationCommand pageWidth: aNumber [
	| path |
	path := (GtPdfwPath build: 
					[:aPath |
					aPath
						moveTo: 0 @ aDestinationCommand top;
						lineTo: aNumber @ aDestinationCommand top])
				spartaPathOn: canvas.
	(canvas stroke)
		paint: (Color green darker alpha: 0.8);
		path: path;
		width: 1.0;
		dashPattern: #(4.0 2.0);
		draw
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawFill: aFillCommand [
	(canvas fill)
		paint: aFillCommand color;
		path: (aFillCommand path spartaPathOn: canvas);
		draw
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawForm: aFormCommand [
	"WRITER.md §W10.1: a form replays its commands under its transform, clipped to its bounds"
	| bounds |
	bounds := aFormCommand form bounds.
	canvas transform
		by: [:aTransform | aTransform multiplyBy: aFormCommand transform asBlMatrix]
		during: 
			[canvas clip by: ((GtPdfwPath rectangle: bounds) spartaPathOn: canvas)
				during: [(self class canvas: canvas) drawCommands: aFormCommand form commands]]
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawGroup: aBeginGroupCommand [
	canvas transform
		by: [:aTransform | aTransform multiplyBy: aBeginGroupCommand transform asBlMatrix]
		during: 
			[aBeginGroupCommand clip clipOn: canvas during: [self drawUntilEndOfGroup]]
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawHighlightOf: aRectangleOrNoBounds under: aMatrix [
	"WRITER.md §W10.1: the command's bounds outlined in red under the transforms of the groups open at that point"
	| corners builder |
	corners := aRectangleOrNoBounds corners
				collect: [:each | (aMatrix transform: each) asFloatPoint].
	corners isEmpty ifTrue: [^self].
	builder := canvas path.
	builder moveTo: corners first.
	corners allButFirst do: [:each | builder lineTo: each].
	builder close.
	(canvas stroke)
		paint: Color red;
		path: builder finish;
		width: 2.0;
		draw
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawImage: anImageCommand [
	"Images are drawn under a local flip, so that they are upright under the page's flip"
	| form rectangle |
	form := anImageCommand image asForm.
	rectangle := anImageCommand rectangle.
	canvas transform by: 
			[:aTransform |
			aTransform
				translateBy: rectangle origin x asFloat @ rectangle corner y asFloat;
				scaleBy: (rectangle width / form width) asFloat
							@ (rectangle height / form height) negated asFloat]
		during: 
			[(canvas fill)
				paint: form;
				path: (0 @ 0 extent: form extent);
				draw]
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawLinkOverlay: aLinkCommand [
	| path |
	path := (GtPdfwPath rectangle: aLinkCommand rectangle)
				spartaPathOn: canvas.
	(canvas fill)
		paint: (Color blue alpha: 0.12);
		path: path;
		draw.
	(canvas stroke)
		paint: (Color blue alpha: 0.7);
		path: path;
		width: 1.0;
		draw
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawPreview: aPagePreview scale: aNumber showingOverlay: aBoolean [
	"WRITER.md §W10.1: one flip (y down) and one scale fit the page into the element"
	| pageSize |
	pageSize := aPagePreview pageSize.
	canvas transform by: 
			[:aTransform |
			aTransform
				translateBy: 0 @ (pageSize height * aNumber) asFloat;
				scaleBy: aNumber asFloat @ aNumber negated asFloat]
		during: 
			[(canvas fill)
				paint: Color white;
				path: (0 @ 0 extent: pageSize width asFloat @ pageSize height asFloat);
				draw.
			self drawCommands: aPagePreview commands.
			aBoolean
				ifTrue: 
					[aPagePreview commands
						do: [:each | each overlayOn: self pageWidth: pageSize width]].
			aPagePreview highlight drawOn: self]
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawStroke: aStrokeCommand [
	| painter |
	painter := canvas stroke.
	painter
		paint: aStrokeCommand color;
		path: (aStrokeCommand path spartaPathOn: canvas).
	aStrokeCommand style applyTo: painter.
	painter draw
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> drawText: aTextCommand [
	"WRITER.md §W10.1: the glyph outlines, scaled by size / unitsPerEm, placed along the advances"
	| run scale x |
	run := aTextCommand glyphRun.
	scale := (run fontSize / run face unitsPerEm) asFloat.
	x := aTextCommand position x.
	run entries do: 
			[:each |
			| outline |
			outline := run face outlineOf: each glyph.
			outline isEmpty
				ifFalse: 
					[canvas transform by: 
							[:aTransform |
							aTransform
								translateBy: x asFloat @ aTextCommand position y asFloat;
								scaleBy: scale @ scale]
						during: 
							[(canvas fill)
								paint: aTextCommand color;
								path: (outline pathOn: canvas);
								draw]].
			x := x + (run pointsOf: each advance)
						- (each adjustment * run fontSize / 1000)]
]

{ #category : 'private' }
GtPdfwPreviewPainter >> drawUntilEndOfGroup [
	[commands atEnd or: [groupEnded]]
		whileFalse: [commands next previewOn: self].
	groupEnded := false
]

{ #category : 'drawing' }
GtPdfwPreviewPainter >> endGroup [
	groupEnded := true
]

{ #category : 'initialization' }
GtPdfwPreviewPainter >> setCanvas: aSpartaCanvas [
	canvas := aSpartaCanvas.
	commands := #() readStream.
	groupEnded := false
]
