"
I am a diff picture that shows only page A, in full size in a scrollable pane, with the areas the layers have in A.
"
Class {
	#name : 'GtPdfiPageADiffPicture',
	#superclass : 'GtPdfiDiffPicture',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'drawing' }
GtPdfiPageADiffPicture >> pictureElementWith: someLayerElements [
	^GtPdfiViewSupport
		pane: (self pageAElementCollecting: someLayerElements) asScrollableElement
		title: (GtPdfiViewSupport titleOf: pageA side: 'A')
]

{ #category : 'accessing' }
GtPdfiPageADiffPicture >> presentationName [
	^'page A'
]
