"
I am an object reserved on first use that is written when its page ends.
"
Class {
	#name : 'GtPdfwPendingObject',
	#superclass : 'Object',
	#instVars : [
		'value',
		'reference',
		'kind'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPendingObject class >> value: aValue reference: aReference kind: aString [
	^self new setValue: aValue reference: aReference kind: aString
]

{ #category : 'accessing' }
GtPdfwPendingObject >> kind [
	^kind
]

{ #category : 'printing' }
GtPdfwPendingObject >> printOn: aStream [
	aStream
		nextPutAll: kind;
		space;
		nextPutAll: reference pdfSummaryString
]

{ #category : 'accessing' }
GtPdfwPendingObject >> reference [
	^reference
]

{ #category : 'initialization' }
GtPdfwPendingObject >> setValue: aValue reference: aReference kind: aString [
	value := aValue.
	reference := aReference.
	kind := aString
]

{ #category : 'accessing' }
GtPdfwPendingObject >> value [
	^value
]

{ #category : 'writing' }
GtPdfwPendingObject >> writeOn: aFileWriter [
	aFileWriter write: value as: reference kind: kind
]
