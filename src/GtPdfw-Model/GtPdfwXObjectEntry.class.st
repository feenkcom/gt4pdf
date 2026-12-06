"
I am what a document writer keeps about an image or form it wrote: its kind, reference and description.
"
Class {
	#name : 'GtPdfwXObjectEntry',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'reference',
		'description'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwXObjectEntry class >> kind: aString reference: aReference description: aDescription [
	^self new setKind: aString reference: aReference description: aDescription
]

{ #category : 'accessing' }
GtPdfwXObjectEntry >> description [
	^description
]

{ #category : 'accessing' }
GtPdfwXObjectEntry >> kind [
	^kind
]

{ #category : 'printing' }
GtPdfwXObjectEntry >> printOn: aStream [
	aStream
		nextPutAll: kind;
		space;
		nextPutAll: reference pdfSummaryString;
		nextPutAll: ': ';
		nextPutAll: description
]

{ #category : 'accessing' }
GtPdfwXObjectEntry >> reference [
	^reference
]

{ #category : 'initialization' }
GtPdfwXObjectEntry >> setKind: aString reference: aReference description: aDescription [
	kind := aString.
	reference := aReference.
	description := aDescription
]
