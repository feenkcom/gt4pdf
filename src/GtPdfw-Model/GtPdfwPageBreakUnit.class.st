"
I place a page break.
"
Class {
	#name : 'GtPdfwPageBreakUnit',
	#superclass : 'GtPdfwFlowUnit',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'testing' }
GtPdfwPageBreakUnit >> drawsMarkers [
	^false
]

{ #category : 'placing' }
GtPdfwPageBreakUnit >> placeIn: aLayout at: anIndex [
	aLayout joinSpacesOf: self.
	aLayout pageBreak
]

{ #category : 'placing' }
GtPdfwPageBreakUnit >> startHeightIn: aLayout at: anIndex [
	^0
]

{ #category : 'placing' }
GtPdfwPageBreakUnit >> startHeightIn: aLayout at: anIndex after: aSpace [
	"Nothing after a page break has to stay with what comes before it"
	^0
]
