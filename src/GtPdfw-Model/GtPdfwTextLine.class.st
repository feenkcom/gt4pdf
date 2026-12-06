"
I am a line made by the line breaker: fragments of runs at their x offsets, and an indent for continued code lines. I make the line's commands.
"
Class {
	#name : 'GtPdfwTextLine',
	#superclass : 'Object',
	#instVars : [
		'fragments',
		'indent'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTextLine class >> empty [
	^self fragments: #() indent: 0
]

{ #category : 'instance creation' }
GtPdfwTextLine class >> fragments: aCollection indent: aNumber [
	^self new setFragments: aCollection asArray indent: aNumber
]

{ #category : 'layout' }
GtPdfwTextLine >> addCommandsTo: aCollection left: aLeft top: aTop height: aHeight pageHeight: aPageHeight origin: anOrigin [
	"WRITER.md §W8.3: backgrounds, then one text command per fragment, then one link per contiguous link fragment"
	| baseline |
	fragments isEmpty ifTrue: [^self].
	baseline := aPageHeight - (self baselineAt: aTop height: aHeight).
	fragments do: 
			[:each |
			each span style
				addBackgroundOver: ((aLeft + each x) @ (aPageHeight - aTop - aHeight)
						extent: each trimmedWidth @ aHeight)
				to: aCollection
				origin: anOrigin].
	fragments do: 
			[:each |
			aCollection add: (each span style
						textCommand: each string
						at: (aLeft + each x) @ baseline
						origin: anOrigin)].
	self linkGroups do: 
			[:each |
			each first span link
				addLinkOver: ((aLeft + each first x) @ (aPageHeight - aTop - aHeight)
						corner: (aLeft + each last x + each last trimmedWidth)
								@ (aPageHeight - aTop))
				to: aCollection
				origin: anOrigin]
]

{ #category : 'layout' }
GtPdfwTextLine >> baselineAt: aTop height: aHeight [
	"WRITER.md §W8.3: top + (height - maxSize) / 2 + maxAscent"
	^aTop
		+ ((aHeight - (fragments inject: 0
						into: [:max :each | max max: each span style fontSize]))
				/ 2)
			+ (fragments inject: 0 into: [:max :each | max max: each span style ascent])
]

{ #category : 'accessing' }
GtPdfwTextLine >> firstStyleOr: anInlineStyle [
	^fragments isEmpty
		ifTrue: [anInlineStyle]
		ifFalse: [fragments first span style]
]

{ #category : 'accessing' }
GtPdfwTextLine >> fragments [
	^fragments
]

{ #category : 'accessing' }
GtPdfwTextLine >> indent [
	^indent
]

{ #category : 'accessing' }
GtPdfwTextLine >> isEmpty [
	^fragments isEmpty
]

{ #category : 'layout' }
GtPdfwTextLine >> linkGroups [
	| groups |
	groups := OrderedCollection new.
	fragments do: 
			[:each |
			(groups notEmpty and: [groups last last span link == each span link])
				ifTrue: [groups last add: each]
				ifFalse: [groups add: (OrderedCollection with: each)]].
	^groups
]

{ #category : 'layout' }
GtPdfwTextLine >> markerBaselineAt: aTop height: aHeight style: anInlineStyle [
	^fragments isEmpty
		ifTrue: [anInlineStyle baselineAt: aTop height: aHeight]
		ifFalse: [self baselineAt: aTop height: aHeight]
]

{ #category : 'printing' }
GtPdfwTextLine >> printOn: aStream [
	aStream
		nextPutAll: (GtPdfwDescriptionText quoted: self text);
		nextPutAll: ' width ';
		nextPutAll: (GtPdfwDescriptionText real: self width)
]

{ #category : 'initialization' }
GtPdfwTextLine >> setFragments: anArray indent: aNumber [
	fragments := anArray.
	indent := aNumber
]

{ #category : 'accessing' }
GtPdfwTextLine >> text [
	^String
		streamContents: [:aStream | fragments do: [:each | aStream nextPutAll: each string]]
]

{ #category : 'accessing' }
GtPdfwTextLine >> width [
	"From the left edge to the end of the last fragment, without trailing spaces"
	^fragments isEmpty
		ifTrue: [0]
		ifFalse: [fragments last x + fragments last trimmedWidth]
]
