"
I am an inline run of a block: text in one style, or a link around runs. The block that holds me carries the origin.
"
Class {
	#name : 'GtPdfwInlineRun',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'copying' }
GtPdfwInlineRun class >> withoutLeadingSpaces: aCollectionOfRuns [
	"The runs with the leading spaces of the first run removed"
	^aCollectionOfRuns isEmpty
		ifTrue: [aCollectionOfRuns]
		ifFalse: 
			[{aCollectionOfRuns first withoutLeadingSpaces}
				, aCollectionOfRuns allButFirst]
]

{ #category : 'layout' }
GtPdfwInlineRun >> addSpansTo: aCollection link: aLinkRunOrNoLinkRun [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwInlineRun >> printOn: aStream [
	aStream nextPutAll: (GtPdfwDescriptionText quoted: self text)
]

{ #category : 'accessing' }
GtPdfwInlineRun >> text [
	self subclassResponsibility
]

{ #category : 'copying' }
GtPdfwInlineRun >> withoutLeadingSpaces [
	self subclassResponsibility
]
