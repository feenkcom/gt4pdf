"
I am a leaf block prepared for placing: its spaces before and after, the markers of the list items it starts, and what it needs to be placed (its broken lines, its size or its rows). Each subclass places its kind of block on a GtPdfwLayout.
"
Class {
	#name : 'GtPdfwFlowUnit',
	#superclass : 'Object',
	#instVars : [
		'block',
		'context',
		'spaceBefore',
		'spaceAfter',
		'markers'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFlowUnit class >> block: aFlowBlock context: aFlowContext spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter [
	^self new
		setBlock: aFlowBlock
		context: aFlowContext
		spaceBefore: aSpaceBefore
		spaceAfter: aSpaceAfter
]

{ #category : 'placing' }
GtPdfwFlowUnit >> addBodyMarkersTo: aCollection top: aTop layout: aLayout origin: anOrigin [
	"For a leaf without text lines: a line of body height at its top"
	self
		addMarkersTo: aCollection
		top: aTop
		line: GtPdfwTextLine empty
		height: aLayout style bodyLineHeight
		layout: aLayout
		origin: anOrigin
]

{ #category : 'placing' }
GtPdfwFlowUnit >> addBoxOfLine: anIndex left: aLeft top: aTop width: aWidth height: aHeight commands: aCollection in: aLayout [
	aLayout
		addBox: (GtPdfwLayoutBox
				block: block
				lineIndex: anIndex
				rectangle: (aLayout
						rectangleLeft: aLeft
						top: aTop
						width: aWidth
						height: aHeight)
				commands: aCollection)
		top: aTop
		bottom: aTop + aHeight
		for: self
]

{ #category : 'building' }
GtPdfwFlowUnit >> addMarker: aListMarker [
	markers add: aListMarker
]

{ #category : 'placing' }
GtPdfwFlowUnit >> addMarkersTo: aCollection top: aTop line: aTextLine height: aHeight layout: aLayout origin: anOrigin [
	"WRITER.md §W8.1: the marker in the face and size of the item's first line, in the body colour"
	| lineStyle markerStyle baseline |
	markers isEmpty ifTrue: [^self].
	lineStyle := aTextLine firstStyleOr: aLayout style bodyStyle.
	markerStyle := GtPdfwInlineStyle
				face: lineStyle face
				size: lineStyle fontSize
				color: aLayout style bodyColor.
	baseline := aLayout pageHeight
				- (aTextLine markerBaselineAt: aTop height: aHeight style: markerStyle).
	markers do: 
			[:each |
			each
				addCommandTo: aCollection
				baseline: baseline
				style: markerStyle
				origin: anOrigin]
]

{ #category : 'placing' }
GtPdfwFlowUnit >> addOverfullProblemOfLine: aNumber in: aLayout [
	"WRITER.md §W8.4: a part that never splits and does not fit in a frame is placed alone and overflows"
	| summary |
	summary := (self originOfLine: aNumber) summary.
	aLayout addProblem: (GtPdfwOverfullBox subject: summary description
				originSummary: summary)
]

{ #category : 'accessing' }
GtPdfwFlowUnit >> block [
	^block
]

{ #category : 'accessing' }
GtPdfwFlowUnit >> context [
	^context
]

{ #category : 'testing' }
GtPdfwFlowUnit >> drawsMarkers [
	^true
]

{ #category : 'accessing' }
GtPdfwFlowUnit >> left [
	^context left
]

{ #category : 'placing' }
GtPdfwFlowUnit >> lineCountToPlaceFrom: anIndex in: aLayout [
	"How many lines from anIndex on go on the current page; 0 moves them to the next page"
	self subclassResponsibility
]

{ #category : 'placing' }
GtPdfwFlowUnit >> originOfLine: anIndex [
	^block origin forBlock: block line: anIndex
]

{ #category : 'placing' }
GtPdfwFlowUnit >> placeIn: aLayout at: anIndex [
	self subclassResponsibility
]

{ #category : 'placing' }
GtPdfwFlowUnit >> placeInParts: aLineCount in: aLayout [
	"WRITER.md §W8.4: a block that splits between lines places the lines that fit, then goes on on the next page"
	| first |
	first := 1.
	[first <= aLineCount] whileTrue: 
			[| count |
			count := self lineCountToPlaceFrom: first in: aLayout.
			count = 0
				ifTrue: [aLayout newPage]
				ifFalse: 
					[self placePart: (first to: first + count - 1) in: aLayout.
					first := first + count.
					first <= aLineCount ifTrue: [aLayout newPage]]]
]

{ #category : 'placing' }
GtPdfwFlowUnit >> placePaddedLine: aTextLine number: anIndex top: aTop padding: aPadding height: aHeight in: aLayout [
	"A text line inside a padded box (code, placeholder); the list markers are drawn with the first line"
	| origin commands |
	origin := self originOfLine: anIndex.
	commands := OrderedCollection new.
	anIndex = 1
		ifTrue: 
			[self
				addMarkersTo: commands
				top: aTop
				line: aTextLine
				height: aHeight
				layout: aLayout
				origin: origin].
	aTextLine
		addCommandsTo: commands
		left: self left + aPadding
		top: aTop
		height: aHeight
		pageHeight: aLayout pageHeight
		origin: origin.
	self
		addBoxOfLine: anIndex
		left: self left + aPadding
		top: aTop
		width: self width - (2 * aPadding)
		height: aHeight
		commands: commands
		in: aLayout
]

{ #category : 'placing' }
GtPdfwFlowUnit >> placePart: anInterval in: aLayout [
	"The lines of one part of a block that splits between lines"
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwFlowUnit >> printOn: aStream [
	aStream
		nextPutAll: 'unit of ';
		print: block
]

{ #category : 'initialization' }
GtPdfwFlowUnit >> setBlock: aFlowBlock context: aFlowContext spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter [
	block := aFlowBlock.
	context := aFlowContext.
	spaceBefore := aSpaceBefore.
	spaceAfter := aSpaceAfter.
	markers := OrderedCollection new
]

{ #category : 'accessing' }
GtPdfwFlowUnit >> spaceAfter [
	^spaceAfter
]

{ #category : 'accessing' }
GtPdfwFlowUnit >> spaceBefore [
	^spaceBefore
]

{ #category : 'placing' }
GtPdfwFlowUnit >> startHeightIn: aLayout at: anIndex [
	"WRITER.md §W8.4: what a heading before this unit must keep with it"
	self subclassResponsibility
]

{ #category : 'placing' }
GtPdfwFlowUnit >> startHeightIn: aLayout at: anIndex after: aSpace [
	^(aSpace max: spaceBefore) + (self startHeightIn: aLayout at: anIndex)
]

{ #category : 'building' }
GtPdfwFlowUnit >> widenAfter: aSpace [
	spaceAfter := spaceAfter max: aSpace
]

{ #category : 'building' }
GtPdfwFlowUnit >> widenBefore: aSpace [
	spaceBefore := spaceBefore max: aSpace
]

{ #category : 'accessing' }
GtPdfwFlowUnit >> width [
	^context width
]
