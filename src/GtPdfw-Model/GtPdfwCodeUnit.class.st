"
I place a code block, in parts with their own background and padding.
"
Class {
	#name : 'GtPdfwCodeUnit',
	#superclass : 'GtPdfwFlowUnit',
	#instVars : [
		'lines'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwCodeUnit class >> block: aFlowBlock context: aFlowContext spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter lines: anArray [
	^(self
		block: aFlowBlock
		context: aFlowContext
		spaceBefore: aSpaceBefore
		spaceAfter: aSpaceAfter) setLines: anArray
]

{ #category : 'placing' }
GtPdfwCodeUnit >> lineCountToPlaceFrom: anIndex in: aLayout [
	"WRITER.md §W8.4: a part fits when its last line and the padding below it fit; at least one line per part at the top of a frame"
	| count |
	count := ((aLayout spaceLeft - (2 * aLayout style codePadding))
				/ aLayout style codeLineHeight) floor
				max: 0.
	count := count min: lines size - anIndex + 1.
	^(count = 0 and: [aLayout isAtTop]) ifTrue: [1] ifFalse: [count]
]

{ #category : 'accessing' }
GtPdfwCodeUnit >> lines [
	^lines
]

{ #category : 'placing' }
GtPdfwCodeUnit >> placeIn: aLayout at: anIndex [
	"WRITER.md §W8.4: a code block splits between any two lines"
	aLayout beginUnit: self.
	self placeInParts: lines size in: aLayout.
	aLayout endUnit: self
]

{ #category : 'placing' }
GtPdfwCodeUnit >> placePart: anInterval in: aLayout [
	"Each part has its own background and padding"
	| style top bottom |
	style := aLayout style.
	top := aLayout top.
	bottom := top + (2 * style codePadding)
				+ (anInterval size * style codeLineHeight).
	self
		addBoxOfLine: 0
		left: self left
		top: top
		width: self width
		height: bottom - top
		commands: 
			{(GtPdfwFillCommand
				path: (GtPdfwPath rectangle: (aLayout
								rectangleLeft: self left
								top: top
								width: self width
								height: bottom - top))
				color: style codeBackground
				rule: GtPdfwNonZeroRule new) withOrigin: (self originOfLine: 0)}
		in: aLayout.
	anInterval withIndexDo: 
			[:lineIndex :position |
			self
				placePaddedLine: (lines at: lineIndex)
				number: lineIndex
				top: top + style codePadding + ((position - 1) * style codeLineHeight)
				padding: style codePadding
				height: style codeLineHeight
				in: aLayout].
	aLayout advanceTo: bottom
]

{ #category : 'initialization' }
GtPdfwCodeUnit >> setLines: anArray [
	lines := anArray
]

{ #category : 'placing' }
GtPdfwCodeUnit >> startHeightIn: aLayout at: anIndex [
	"WRITER.md §W8.4: padding plus 2 lines; the padding below is part of it, as a part fits only with it"
	^2 * aLayout style codePadding
		+ ((lines size min: 2) * aLayout style codeLineHeight)
]
