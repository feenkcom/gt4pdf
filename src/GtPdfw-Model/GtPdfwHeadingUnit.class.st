"
I place a heading: I keep it with the start of what follows, and add its destination and outline item.
"
Class {
	#name : 'GtPdfwHeadingUnit',
	#superclass : 'GtPdfwLinesUnit',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'placing' }
GtPdfwHeadingUnit >> addCommandsBeforeLine: anIndex top: aTop in: aLayout to: aCollection origin: anOrigin [
	anIndex = 1
		ifTrue: 
			[self
				addNavigationTo: aCollection
				top: aTop
				in: aLayout
				origin: anOrigin].
	super
		addCommandsBeforeLine: anIndex
		top: aTop
		in: aLayout
		to: aCollection
		origin: anOrigin
]

{ #category : 'placing' }
GtPdfwHeadingUnit >> addNavigationTo: aCollection top: aTop in: aLayout origin: anOrigin [
	"WRITER.md §W8.7: every heading has a destination at the top of its first line; levels 2 and 3 are outline items of level L + 1 and L + 2"
	| name |
	name := aLayout nextHeadingDestination.
	aCollection
		add: ((GtPdfwDestinationCommand name: name top: aLayout pageHeight - aTop)
				withOrigin: anOrigin).
	block level <= 3
		ifTrue: 
			[aCollection
				add: ((GtPdfwOutlineCommand
						title: block text
						level: aLayout chapterLevel + block level - 1
						destination: name) withOrigin: anOrigin)]
]

{ #category : 'placing' }
GtPdfwHeadingUnit >> placeIn: aLayout at: anIndex [
	"WRITER.md §W8.4: a heading stays with what follows, unless it is at the top of a frame"
	aLayout beginUnit: self.
	aLayout newPageUnlessFits: (self startHeightIn: aLayout at: anIndex).
	self placeInParts: lines size in: aLayout.
	aLayout endUnit: self
]

{ #category : 'placing' }
GtPdfwHeadingUnit >> startHeightIn: aLayout at: anIndex [
	"WRITER.md §W8.4: for a heading, that heading and its own start"
	^self height + (aLayout startHeightAfter: anIndex space: spaceAfter)
]
