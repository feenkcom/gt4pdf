"
I am a diff picture that shows only page B, in full size in a scrollable pane, with the areas the layers have in B.
"
Class {
	#name : 'GtPdfiPageBDiffPicture',
	#superclass : 'GtPdfiDiffPicture',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'drawing' }
GtPdfiPageBDiffPicture >> pictureElementWith: someLayerElements [
	^GtPdfiViewSupport
		pane: (self pageBElementCollecting: someLayerElements) asScrollableElement
		title: (GtPdfiViewSupport titleOf: pageB side: 'B')
]

{ #category : 'accessing' }
GtPdfiPageBDiffPicture >> presentationName [
	^'page B'
]
