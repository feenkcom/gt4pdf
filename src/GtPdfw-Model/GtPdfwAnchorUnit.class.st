"
I place an anchor: its destination waits for the next box placed.
"
Class {
	#name : 'GtPdfwAnchorUnit',
	#superclass : 'GtPdfwFlowUnit',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'placing' }
GtPdfwAnchorUnit >> boxAt: aTop in: aLayout [
	^GtPdfwLayoutBox
		block: block
		lineIndex: 0
		rectangle: (aLayout
				rectangleLeft: self left
				top: aTop
				width: self width
				height: 0)
		commands: 
			{(GtPdfwDestinationCommand name: block name top: aLayout pageHeight - aTop)
				withOrigin: (self originOfLine: 0)}
]

{ #category : 'testing' }
GtPdfwAnchorUnit >> drawsMarkers [
	^false
]

{ #category : 'placing' }
GtPdfwAnchorUnit >> placeIn: aLayout at: anIndex [
	aLayout joinSpacesOf: self.
	aLayout addPendingAnchor: self
]

{ #category : 'placing' }
GtPdfwAnchorUnit >> startHeightIn: aLayout at: anIndex [
	^0
]

{ #category : 'placing' }
GtPdfwAnchorUnit >> startHeightIn: aLayout at: anIndex after: aSpace [
	"WRITER.md §W8.4: an anchor is skipped when a heading looks at what follows it"
	^aLayout startHeightAfter: anIndex
		space: (aSpace max: (spaceBefore max: spaceAfter))
]
