"
I place a placeholder's box and lines, never split.
"
Class {
	#name : 'GtPdfwPlaceholderUnit',
	#superclass : 'GtPdfwFlowUnit',
	#instVars : [
		'lines'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPlaceholderUnit class >> block: aBlock context: aFlowContext spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter lines: aCollection [
	^(self
		block: aBlock
		context: aFlowContext
		spaceBefore: aSpaceBefore
		spaceAfter: aSpaceAfter) setLines: aCollection asArray
]

{ #category : 'accessing' }
GtPdfwPlaceholderUnit >> heightIn: aLayout [
	^2 * aLayout style placeholderPadding
		+ (lines size * aLayout style placeholderLineHeight)
]

{ #category : 'placing' }
GtPdfwPlaceholderUnit >> placeIn: aLayout at: anIndex [
	"WRITER.md §W8.1: a box over the available width, 0.5 wide, padding 6, the text left-aligned; it never splits"
	| style top height |
	style := aLayout style.
	aLayout beginUnit: self.
	aLayout newPageUnlessFits: (self heightIn: aLayout).
	top := aLayout top.
	height := self heightIn: aLayout.
	self
		addBoxOfLine: 0
		left: self left
		top: top
		width: self width
		height: height
		commands: 
			{(GtPdfwStrokeCommand
				path: (GtPdfwPath rectangle: (aLayout
								rectangleLeft: self left
								top: top
								width: self width
								height: height))
				color: style placeholderBoxColor
				style: (GtPdfwStrokeStyle default withWidth: style placeholderBoxWidth))
					withOrigin: (self originOfLine: 0)}
		in: aLayout.
	lines withIndexDo: 
			[:line :index |
			self
				placePaddedLine: line
				number: index
				top: top + style placeholderPadding
						+ ((index - 1) * style placeholderLineHeight)
				padding: style placeholderPadding
				height: style placeholderLineHeight
				in: aLayout].
	top + height > aLayout frameBottom
		ifTrue: [self addOverfullProblemOfLine: 0 in: aLayout].
	aLayout advanceTo: top + height.
	aLayout endUnit: self
]

{ #category : 'initialization' }
GtPdfwPlaceholderUnit >> setLines: anArray [
	lines := anArray
]

{ #category : 'placing' }
GtPdfwPlaceholderUnit >> startHeightIn: aLayout at: anIndex [
	^self heightIn: aLayout
]
