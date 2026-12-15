"
I am a link to a named destination of the document.
"
Class {
	#name : 'GtPdfwDestinationTarget',
	#superclass : 'GtPdfwLinkTarget',
	#instVars : [
		'name'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDestinationTarget class >> name: aString [
	^self new setName: aString
]

{ #category : 'writing' }
GtPdfwDestinationTarget >> addEntryTo: anAnnotationDictionary [
	anAnnotationDictionary at: 'Dest'
		put: (GtPdfwLiteralString destinationName: name)
]

{ #category : 'printing' }
GtPdfwDestinationTarget >> description [
	^'to destination ' , (GtPdfwDescriptionText quoted: name)
]

{ #category : 'accessing' }
GtPdfwDestinationTarget >> name [
	^name
]

{ #category : 'writing' }
GtPdfwDestinationTarget >> registerWith: aDocumentWriter originSummary: anOriginSummary [
	aDocumentWriter noteLinkToDestination: name originSummary: anOriginSummary
]

{ #category : 'initialization' }
GtPdfwDestinationTarget >> setName: aString [
	name := aString
]
