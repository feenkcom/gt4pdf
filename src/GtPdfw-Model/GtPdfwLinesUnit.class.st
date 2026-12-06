"
I place the lines of a paragraph, splitting it between lines as WRITER.md §W8.4 says.
"
Class {
	#name : 'GtPdfwLinesUnit',
	#superclass : 'GtPdfwFlowUnit',
	#instVars : [
		'lines',
		'lineHeight'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLinesUnit class >> block: aBlock context: aFlowContext spaceBefore: aSpaceBefore spaceAfter: aSpaceAfter lines: aCollection lineHeight: aLineHeight [
	^(self
		block: aBlock
		context: aFlowContext
		spaceBefore: aSpaceBefore
		spaceAfter: aSpaceAfter) setLines: aCollection asArray
			lineHeight: aLineHeight
]

{ #category : 'placing' }
GtPdfwLinesUnit >> addCommandsBeforeLine: anIndex top: aTop in: aLayout to: aCollection origin: anOrigin [
	anIndex = 1
		ifTrue: 
			[self
				addMarkersTo: aCollection
				top: aTop
				line: lines first
				height: lineHeight
				layout: aLayout
				origin: anOrigin]
]

{ #category : 'placing' }
GtPdfwLinesUnit >> countOfLinesFittingFrom: anIndex in: aLayout [
	^self
		linesToTake: lines size - anIndex + 1
		fitting: (aLayout lineCountFitting: lineHeight)
		atTop: aLayout isAtTop
]

{ #category : 'accessing' }
GtPdfwLinesUnit >> height [
	^lines size * lineHeight
]

{ #category : 'accessing' }
GtPdfwLinesUnit >> lines [
	^lines
]

{ #category : 'placing' }
GtPdfwLinesUnit >> linesToTake: aCount fitting: aFittingCount atTop: aBoolean [
	"WRITER.md §W8.4: as many lines as fit, keeping at least 2 on each side of a split of 4 lines or more; otherwise the block moves, unless it is at the top of a frame"
	aFittingCount >= aCount ifTrue: [^aCount].
	(aCount >= 4 and: [(aFittingCount min: aCount - 2) >= 2])
		ifTrue: [^aFittingCount min: aCount - 2].
	^aBoolean ifTrue: [aFittingCount max: 1] ifFalse: [0]
]

{ #category : 'placing' }
GtPdfwLinesUnit >> placeIn: aLayout at: anIndex [
	aLayout beginUnit: self.
	self placeLinesIn: aLayout.
	aLayout endUnit: self
]

{ #category : 'placing' }
GtPdfwLinesUnit >> placeLine: anIndex in: aLayout [
	| top origin commands |
	top := aLayout top.
	origin := self originOfLine: anIndex.
	commands := OrderedCollection new.
	self
		addCommandsBeforeLine: anIndex
		top: top
		in: aLayout
		to: commands
		origin: origin.
	(lines at: anIndex)
		addCommandsTo: commands
		left: self left
		top: top
		height: lineHeight
		pageHeight: aLayout pageHeight
		origin: origin.
	self
		addBoxOfLine: anIndex
		left: self left
		top: top
		width: self width
		height: lineHeight
		commands: commands
		in: aLayout.
	aLayout advanceTo: top + lineHeight
]

{ #category : 'placing' }
GtPdfwLinesUnit >> placeLines: anInterval in: aLayout [
	anInterval do: [:each | self placeLine: each in: aLayout]
]

{ #category : 'placing' }
GtPdfwLinesUnit >> placeLinesIn: aLayout [
	self placeLinesInParts: lines size in: aLayout
]

{ #category : 'initialization' }
GtPdfwLinesUnit >> setLines: anArray lineHeight: aLineHeight [
	lines := anArray.
	lineHeight := aLineHeight
]

{ #category : 'placing' }
GtPdfwLinesUnit >> startHeightIn: aLayout at: anIndex [
	"WRITER.md §W8.4: two lines, or all lines when fewer"
	^(lines size min: 2) * lineHeight
]
