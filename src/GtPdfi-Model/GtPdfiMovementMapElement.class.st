"
I am the element of the Move map view of a changed text positioning operation. I show an overview GtPdfiMovementPicture that can be zoomed, reset, dragged and recentred by double-click, a close-up around both line origins, and a legend.
"
Class {
	#name : 'GtPdfiMovementMapElement',
	#superclass : 'BlElement',
	#instVars : [
		'change',
		'start',
		'overview',
		'content'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMovementMapElement class >> change: aChange [
	^self new setChange: aChange
]

{ #category : 'legend' }
GtPdfiMovementMapElement >> arrowSample [
	^(BlElement new)
		size: 30 @ 13;
		addChild: ((BlLineElement new)
					fromAnchor: (BlAbsolutePositionAnchor position: 1 @ 6);
					toAnchor: (BlAbsolutePositionAnchor position: 28 @ 6);
					border: (BlBorder paint: Color red width: 2);
					toHead: (BlArrowheadSimpleArrow new
								border: (BlBorder paint: Color red width: 2));
					yourself);
		yourself
]

{ #category : 'legend' }
GtPdfiMovementMapElement >> boxSampleOf: aColor [
	^(BlElement new)
		size: 16 @ 11;
		border: (BlBorder paint: aColor width: 1);
		yourself
]

{ #category : 'legend' }
GtPdfiMovementMapElement >> crossSampleOf: aColor [
	^(BlElement new)
		size: 13 @ 13;
		addChild: ((BlElement new)
					relocate: 0 @ 6;
					size: 13 @ 2;
					background: aColor;
					yourself);
		addChild: ((BlElement new)
					relocate: 6 @ 0;
					size: 2 @ 13;
					background: aColor;
					yourself);
		yourself
]

{ #category : 'legend' }
GtPdfiMovementMapElement >> legendFor: aCloseUp [
	^(BlElement new)
		layout: BlLinearLayout vertical;
		constraintsDo: 
				[:constraints |
				constraints horizontal fitContent.
				constraints vertical fitContent];
		margin: (BlInsets top: 8);
		addChild: (self rowWith: (Array with: (self boxSampleOf: overview colorA)
							with: (self crossSampleOf: overview colorA))
					text: 'A: the glyphs this operation positions, and its line origin '
							, (GtPdfiViewSupport pointText: change lineOriginInA));
		addChild: (self rowWith: (Array with: (self boxSampleOf: overview colorB)
							with: (self crossSampleOf: overview colorB))
					text: 'B: the glyphs this operation positions, and its line origin '
							, (GtPdfiViewSupport pointText: change lineOriginInB));
		addChild: (self rowWith: (Array with: self arrowSample)
					text: 'the move ' , (GtPdfiViewSupport pointText: change movement)
							, ' pt from A''s to B''s line origin; top: drawn '
								, overview arrowScaleDescription , ', bottom: to scale');
		addChild: (self rowWith: #()
					text: 'top: ' , overview factorDescription , ', '
							, change operationA rendering backdropDescription
								, '; bottom: around the line origins, ' , aCloseUp factorDescription);
		addChild: (self rowWith: #()
					text: 'top picture: zoom and reset with the view actions, drag to pan, double-click to center on a point');
		addChild: (self rowWith: #()
					text: 'positions in pt, ' , change operationA pageSpaceName
							, '; move the pointer over a picture to read them');
		yourself
]

{ #category : 'zooming' }
GtPdfiMovementMapElement >> panBy: aPageDelta [
	overview := overview pannedBy: aPageDelta.
	self refresh
]

{ #category : 'zooming' }
GtPdfiMovementMapElement >> recenterOn: aPagePoint [
	overview := overview centeredAt: aPagePoint.
	self refresh
]

{ #category : 'drawing' }
GtPdfiMovementMapElement >> refresh [
	| closeUp |
	closeUp := GtPdfiMovementPicture closeUpOf: change.
	content removeChildren.
	content
		addChild: (overview overviewElementFor: self);
		addChild: ((closeUp closeUpElement)
					margin: (BlInsets top: 8);
					yourself);
		addChild: (self legendFor: closeUp)
]

{ #category : 'zooming' }
GtPdfiMovementMapElement >> reset [
	overview := start.
	self refresh
]

{ #category : 'legend' }
GtPdfiMovementMapElement >> rowWith: someSamples text: aString [
	^(BlElement new)
		layout: BlLinearLayout horizontal;
		constraintsDo: 
				[:constraints |
				constraints horizontal fitContent.
				constraints vertical fitContent];
		margin: (BlInsets bottom: 2);
		addChildren: (someSamples collect: 
						[:each |
						each
							margin: (BlInsets
										top: 4
										right: 4
										bottom: 0
										left: 0);
							yourself]);
		addChild: (GtPdfiMovementPicture label: aString);
		yourself
]

{ #category : 'initialization' }
GtPdfiMovementMapElement >> setChange: aChange [
	"The view's actions reach this element as the view content (aTab viewContentElement), so it keeps its zoom and position itself"
	change := aChange.
	start := GtPdfiMovementPicture overviewOf: aChange.
	overview := start.
	content := (BlElement new)
				layout: BlLinearLayout vertical;
				constraintsDo: 
						[:constraints |
						constraints horizontal fitContent.
						constraints vertical fitContent];
				padding: (BlInsets all: 5);
				yourself.
	self
		layout: BlFrameLayout new;
		constraintsDo: 
				[:constraints |
				constraints horizontal matchParent.
				constraints vertical matchParent];
		addChild: content asScrollableElement.
	self refresh
]

{ #category : 'zooming' }
GtPdfiMovementMapElement >> zoomBy: aNumber [
	overview := overview zoomedBy: aNumber.
	self refresh
]
