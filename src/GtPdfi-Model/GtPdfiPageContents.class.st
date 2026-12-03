"
I am the content source of a page: its content streams, decoded and joined by one LF when there are several, read with the page resources from the initial graphics state. When the crop box differs from the media box, the expected units of the page are wrapped in a clip and a pop clip.
"
Class {
	#name : 'GtPdfiPageContents',
	#superclass : 'GtPdfiContentSource',
	#instVars : [
		'page',
		'streamObjects'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiPageContents class >> page: aPage [
	^self new setPage: aPage
]

{ #category : 'initialization' }
GtPdfiPageContents >> contentBytes [
	"INSTRUCTIONS §7.1: several content streams are parsed as one, joined by LF"
	| decoded |
	decoded := streamObjects collect: 
					[:each |
					each value decodedOr: (GtPdfiDecodedStream bytes: #[]
								name: 'object ' , each number printString , ' (not decoded)')].
	^decoded size = 1
		ifTrue: [decoded first]
		ifFalse: 
			[GtPdfiConcatenatedContent parts: decoded
				name: 'contents of page ' , page number printString]
]

{ #category : 'attribution' }
GtPdfiPageContents >> expectedUnitsFor: aSourceRendering [
	"INSTRUCTIONS §7.5: a crop box that differs from the media box clips the whole page contents"
	| units isCropped |
	units := OrderedCollection new.
	isCropped := (page cropBox = page mediaBox) not.
	isCropped
		ifTrue: 
			[units add: (GtPdfiExpectedUnit kind: GtPdfiUnitKind clipPath owner: self)].
	(GtPdfiExpectedUnitWalk
		source: self
		sourceRendering: aSourceRendering
		units: units) walk.
	isCropped
		ifTrue: 
			[units add: (GtPdfiExpectedUnit kind: GtPdfiUnitKind popClip owner: self)].
	^units
]

{ #category : 'accessing' }
GtPdfiPageContents >> page [
	^page
]

{ #category : 'attribution' }
GtPdfiPageContents >> rendering [
	^page rendering
]

{ #category : 'initialization' }
GtPdfiPageContents >> setPage: aPage [
	page := aPage.
	streamObjects := aPage contentStreamObjects.
	self
		setDocument: aPage document
		resources: aPage resources
		bytes: self contentBytes
		depth: 0.
	self buildFrom: GtPdfiGraphicsState initial
]

{ #category : 'accessing' }
GtPdfiPageContents >> streamObjects [
	^streamObjects
]

{ #category : 'accessing' }
GtPdfiPageContents >> summaryItems [
	^
	{'Page' -> page.
	'Content streams' -> streamObjects}
]

{ #category : 'accessing' }
GtPdfiPageContents >> title [
	^'page ' , page number printString , ' contents'
]
