"
I am the abstract rule that hides expected noise from the object diff. By default I cover no path and no stream content; my subclasses cover the trailer /ID, one entry of the Info dictionary or the content of /Metadata streams, and my class side answers the default rules used by GtPdfiDocumentDiff.
"
Class {
	#name : 'GtPdfiNoiseRule',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiNoiseRule class >> defaultRules [
	"INSTRUCTIONS §8.1"
	^
	{GtPdfiTrailerIdNoiseRule new.
	GtPdfiInfoEntryNoiseRule key: 'CreationDate'.
	GtPdfiInfoEntryNoiseRule key: 'ModDate'.
	GtPdfiInfoEntryNoiseRule key: 'Producer'.
	GtPdfiInfoEntryNoiseRule key: 'Creator'.
	GtPdfiMetadataContentNoiseRule new}
]

{ #category : 'testing' }
GtPdfiNoiseRule >> coversContentOf: aStream and: anotherStream [
	^false
]

{ #category : 'testing' }
GtPdfiNoiseRule >> coversPath: aPath in: anObjectDiff [
	^false
]

{ #category : 'accessing' }
GtPdfiNoiseRule >> description [
	^self subclassResponsibility
]

{ #category : 'views' }
GtPdfiNoiseRule >> gtDescriptionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'A diff with this rule does not report differences of '
				, self description , '.'
		on: aView
		title: 'Description'
		priority: 10)
		question: 'Which differences does this noise rule keep out of a diff?';
		yourself
]

{ #category : 'printing' }
GtPdfiNoiseRule >> printOn: aStream [
	aStream
		nextPutAll: 'noise: ';
		nextPutAll: self description
]
