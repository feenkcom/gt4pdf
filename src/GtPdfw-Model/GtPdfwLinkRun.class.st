"
I am a link around inline runs: their fragments on a line become one link command to my target.
"
Class {
	#name : 'GtPdfwLinkRun',
	#superclass : 'GtPdfwInlineRun',
	#instVars : [
		'runs',
		'target'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLinkRun class >> runs: aCollection target: aLinkTarget [
	^self new setRuns: aCollection asArray target: aLinkTarget
]

{ #category : 'layout' }
GtPdfwLinkRun >> addLinkOver: aRectangle to: aCollection origin: anOrigin [
	aCollection add: ((GtPdfwLinkCommand rectangle: aRectangle target: target)
				withOrigin: anOrigin)
]

{ #category : 'layout' }
GtPdfwLinkRun >> addSpansTo: aCollection link: aLinkRunOrNoLink [
	runs do: [:each | each addSpansTo: aCollection link: self]
]

{ #category : 'printing' }
GtPdfwLinkRun >> printOn: aStream [
	super printOn: aStream.
	aStream
		space;
		nextPutAll: target description
]

{ #category : 'accessing' }
GtPdfwLinkRun >> runs [
	^runs
]

{ #category : 'initialization' }
GtPdfwLinkRun >> setRuns: anArray target: aLinkTarget [
	runs := anArray.
	target := aLinkTarget
]

{ #category : 'accessing' }
GtPdfwLinkRun >> target [
	^target
]

{ #category : 'accessing' }
GtPdfwLinkRun >> text [
	^String
		streamContents: [:aStream | runs do: [:each | aStream nextPutAll: each text]]
]

{ #category : 'copying' }
GtPdfwLinkRun >> withoutLeadingSpaces [
	^runs isEmpty
		ifTrue: [self]
		ifFalse: 
			[GtPdfwLinkRun runs: {runs first withoutLeadingSpaces} , runs allButFirst
				target: target]
]
