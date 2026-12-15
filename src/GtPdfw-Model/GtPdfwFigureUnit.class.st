"
I place a scaled figure and its centred caption, never split.
"
Class {
	#name : 'GtPdfwFigureUnit',
	#superclass : 'GtPdfwFlowUnit',
	#instVars : [
		'size',
		'captionLines'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFigureUnit class >> block: aFlowBlock context: aFlowContext spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter size: aPoint captionLines: aCollection [
	^(self
		block: aFlowBlock
		context: aFlowContext
		spaceBefore: aSpaceBefore
		spaceAfter: aSpaceAfter) setSize: aPoint captionLines: aCollection asArray
]

{ #category : 'accessing' }
GtPdfwFigureUnit >> heightIn: aLayout [
	"WRITER.md §W8.1: the caption starts 2 below the figure"
	^size y + (captionLines isEmpty
				ifTrue: [0]
				ifFalse: 
					[aLayout style captionSpaceBefore
						+ (captionLines size * aLayout style captionLineHeight)])
]

{ #category : 'placing' }
GtPdfwFigureUnit >> placeCaptionLine: aTextLine number: anIndex top: aTop in: aLayout [
	"WRITER.md §W8.1: caption lines are centred"
	| lineHeight commands |
	lineHeight := aLayout style captionLineHeight.
	commands := OrderedCollection new.
	aTextLine
		addCommandsTo: commands
		left: self left + ((self width - aTextLine width) / 2)
		top: aTop
		height: lineHeight
		pageHeight: aLayout pageHeight
		origin: (self originOfLine: anIndex).
	self
		addBoxOfLine: anIndex
		left: self left
		top: aTop
		width: self width
		height: lineHeight
		commands: commands
		in: aLayout
]

{ #category : 'placing' }
GtPdfwFigureUnit >> placeIn: aLayout at: anIndex [
	"WRITER.md §W8.4: a figure and its caption never split; they move together unless at the top of a frame; centred"
	| style top left origin commands |
	style := aLayout style.
	aLayout beginUnit: self.
	aLayout newPageUnlessFits: (self heightIn: aLayout).
	top := aLayout top.
	left := self left + ((self width - size x) / 2).
	origin := self originOfLine: 0.
	commands := OrderedCollection new.
	self
		addBodyMarkersTo: commands
		top: top
		layout: aLayout
		origin: origin.
	commands
		add: ((block picture figureCommandIn: (aLayout
						rectangleLeft: left
						top: top
						width: size x
						height: size y))
				withOrigin: origin).
	self
		addBoxOfLine: 0
		left: left
		top: top
		width: size x
		height: size y
		commands: commands
		in: aLayout.
	captionLines withIndexDo: 
			[:line :index |
			self
				placeCaptionLine: line
				number: index
				top: top + size y + style captionSpaceBefore
						+ ((index - 1) * style captionLineHeight)
				in: aLayout].
	top + (self heightIn: aLayout) > aLayout frameBottom
		ifTrue: [self addOverfullProblemOfLine: 0 in: aLayout].
	aLayout advanceTo: top + (self heightIn: aLayout).
	aLayout endUnit: self
]

{ #category : 'initialization' }
GtPdfwFigureUnit >> setSize: aPoint captionLines: anArray [
	size := aPoint.
	captionLines := anArray
]

{ #category : 'placing' }
GtPdfwFigureUnit >> startHeightIn: aLayout at: anIndex [
	^self heightIn: aLayout
]
