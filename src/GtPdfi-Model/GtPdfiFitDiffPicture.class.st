"
I am a diff picture that crops pages A and B to one window enclosing the drawn content of both pages and every highlighted area, and scales them side by side together to fit the view.
"
Class {
	#name : 'GtPdfiFitDiffPicture',
	#superclass : 'GtPdfiDiffPicture',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'drawing' }
GtPdfiFitDiffPicture >> paneOf: anElement [
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal fitContent.
				constraints vertical fitContent];
		padding: (BlInsets all: 1);
		margin: (BlInsets all: 4);
		border: (BlBorder paint: Color veryLightGray width: 1);
		addChild: anElement;
		yourself
]

{ #category : 'drawing' }
GtPdfiFitDiffPicture >> pictureElementWith: someLayerElements [
	"Both pages cropped to the same window, A left and B right, scaled together so that the whole diff is visible"
	^(BlScalableElement on: ((BlElement new)
				layout: BlLinearLayout horizontal;
				constraintsDo: 
						[:constraints |
						constraints horizontal fitContent.
						constraints vertical fitContent];
				addChild: (self paneOf: (self pageAElementCollecting: someLayerElements));
				addChild: (self paneOf: (self pageBElementCollecting: someLayerElements));
				yourself))
		fitAll;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		yourself
]

{ #category : 'accessing' }
GtPdfiFitDiffPicture >> presentationName [
	^'scaled to fit'
]

{ #category : 'drawing' }
GtPdfiFitDiffPicture >> window [
	"Everything drawn on either page and every highlighted area, so that both pages show the same region"
	| areas |
	areas := OrderedCollection new.
	areas
		add: pageA rendering contentArea;
		add: pageB rendering contentArea.
	layers do: 
			[:each |
			areas
				addAll: each areasInA;
				addAll: each areasInB].
	^areas inject: GtPdfiNoArea new
		into: [:sum :each | (sum union: each) boundingArea]
]
