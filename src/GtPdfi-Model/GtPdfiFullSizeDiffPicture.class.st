"
I am a diff picture that shows pages A and B side by side in full size, each in its own scrollable pane.
"
Class {
	#name : 'GtPdfiFullSizeDiffPicture',
	#superclass : 'GtPdfiDiffPicture',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'drawing' }
GtPdfiFullSizeDiffPicture >> pictureElementWith: someLayerElements [
	^GtPdfiViewSupport
		sideBySide: (self pageAElementCollecting: someLayerElements)
				asScrollableElement
		title: (GtPdfiViewSupport titleOf: pageA side: 'A')
		and: (self pageBElementCollecting: someLayerElements) asScrollableElement
		title: (GtPdfiViewSupport titleOf: pageB side: 'B')
]

{ #category : 'accessing' }
GtPdfiFullSizeDiffPicture >> presentationName [
	^'full size'
]
