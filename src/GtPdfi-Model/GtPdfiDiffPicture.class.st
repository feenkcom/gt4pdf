"
I am the abstract picture of pages A and B with overlay layers and a toggle per layer. My subclasses lay it out: both pages scaled to fit a shared window, both in full size, or only page A or only page B in full size; my view actions open these presentations.
"
Class {
	#name : 'GtPdfiDiffPicture',
	#superclass : 'Object',
	#instVars : [
		'pageA',
		'pageB',
		'layers'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDiffPicture class >> pageA: aPage pageB: anotherPage layers: someLayers [
	^self new setPageA: aPage pageB: anotherPage layers: someLayers
]

{ #category : 'converting' }
GtPdfiDiffPicture >> asFit [
	^GtPdfiFitDiffPicture pageA: pageA pageB: pageB layers: layers
]

{ #category : 'converting' }
GtPdfiDiffPicture >> asFullSize [
	^GtPdfiFullSizeDiffPicture pageA: pageA pageB: pageB layers: layers
]

{ #category : 'converting' }
GtPdfiDiffPicture >> asPageA [
	^GtPdfiPageADiffPicture pageA: pageA pageB: pageB layers: layers
]

{ #category : 'converting' }
GtPdfiDiffPicture >> asPageB [
	^GtPdfiPageBDiffPicture pageA: pageA pageB: pageB layers: layers
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> element [
	"Every build has its own layer elements, so a toggle only shows or hides those of this picture"
	| layerElements |
	layerElements := layers collect: [:each | OrderedCollection new].
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		background: Color white;
		addChild: (self toggleRowFor: layerElements);
		addChild: (self shownPictureElementWith: layerElements);
		yourself
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> elementWithoutToggles [
	^(self
		shownPictureElementWith: (layers collect: [:each | OrderedCollection new]))
		background: Color white;
		yourself
]

{ #category : 'views' }
GtPdfiDiffPicture >> gtPictureFor: aView [
	<gtView>
	^(self withActions: aView explicit)
		title: 'Picture';
		question: 'Where are the highlighted areas of this diff on the two pages?';
		priority: 1;
		stencil: [self element]
]

{ #category : 'accessing' }
GtPdfiDiffPicture >> layers [
	^layers
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> pageAElementCollecting: someLayerElements [
	^self
		pageElementOf: pageA
		areasOf: [:each | each areasInA]
		collecting: someLayerElements
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> pageBElementCollecting: someLayerElements [
	^self
		pageElementOf: pageB
		areasOf: [:each | each areasInB]
		collecting: someLayerElements
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> pageElementOf: aPage areasOf: anAreasBlock collecting: someLayerElements [
	^aPage rendering
		layeredElementWith: (layers
				collect: [:each | (anAreasBlock value: each) -> each color])
		collecting: someLayerElements
		within: self window
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> pictureElementWith: someLayerElements [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiDiffPicture >> presentationName [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiDiffPicture >> printOn: aStream [
	aStream
		nextPutAll: self presentationName;
		nextPutAll: ': ';
		nextPutAll: (GtPdfiViewSupport titleOf: pageA side: 'A');
		nextPutAll: ' / ';
		nextPutAll: (GtPdfiViewSupport titleOf: pageB side: 'B');
		nextPutAll: ' (';
		print: layers size;
		nextPutAll: ' layers)'
]

{ #category : 'initialization' }
GtPdfiDiffPicture >> setPageA: aPage pageB: anotherPage layers: someLayers [
	pageA := aPage.
	pageB := anotherPage.
	layers := someLayers asArray
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> shownPictureElementWith: someLayerElements [
	"The picture with every layer shown or hidden as the layer starts"
	| picture |
	picture := self pictureElementWith: someLayerElements.
	layers with: someLayerElements
		do: [:layer :elements | layer showInitially: elements].
	^picture
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> toggleRowFor: someLayerElements [
	^(BlElement new)
		layout: BlFlowLayout horizontal;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical fitContent];
		addChildren: (layers with: someLayerElements
					collect: [:layer :elements | layer toggleButtonFor: elements]);
		yourself
]

{ #category : 'drawing' }
GtPdfiDiffPicture >> window [
	^GtPdfiNoArea new
]

{ #category : 'views' }
GtPdfiDiffPicture >> withActions: aView [
	"The presentations of this picture: each page in full size, both in full size, both scaled to fit"
	^aView
		actionButtonLabel: 'A'
			tooltip: 'Page A in full size, with these highlights'
			action: [:aButton | aButton phlow spawnObject: self asPageA];
		actionButtonLabel: 'B'
			tooltip: 'Page B in full size, with these highlights'
			action: [:aButton | aButton phlow spawnObject: self asPageB];
		actionButtonLabel: 'Full size'
			tooltip: 'Both pages in full size'
			action: [:aButton | aButton phlow spawnObject: self asFullSize];
		actionButtonLabel: 'Fit'
			tooltip: 'Both pages scaled to fit'
			action: [:aButton | aButton phlow spawnObject: self asFit];
		yourself
]
