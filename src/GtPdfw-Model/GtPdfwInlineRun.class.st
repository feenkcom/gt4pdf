"
I am an inline run of a block: text in one style, or a link around runs. Every run has an origin.
"
Class {
	#name : 'GtPdfwInlineRun',
	#superclass : 'Object',
	#instVars : [
		'origin'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'layout' }
GtPdfwInlineRun >> addSpansTo: aCollection link: aLinkRunOrNoLink [
	self subclassResponsibility
]

{ #category : 'initialization' }
GtPdfwInlineRun >> initialize [
	super initialize.
	origin := GtPdfwNoOrigin new
]

{ #category : 'accessing' }
GtPdfwInlineRun >> origin [
	^origin
]

{ #category : 'printing' }
GtPdfwInlineRun >> printOn: aStream [
	aStream nextPutAll: (GtPdfwDescriptionText quoted: self text)
]

{ #category : 'initialization' }
GtPdfwInlineRun >> setOrigin: anOrigin [
	origin := anOrigin
]

{ #category : 'accessing' }
GtPdfwInlineRun >> text [
	self subclassResponsibility
]

{ #category : 'copying' }
GtPdfwInlineRun >> withOrigin: anOrigin [
	^self copy setOrigin: anOrigin
]

{ #category : 'copying' }
GtPdfwInlineRun >> withoutLeadingSpaces [
	self subclassResponsibility
]
