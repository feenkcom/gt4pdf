"
I am a page size in points; A4 and Letter are predefined.
"
Class {
	#name : 'GtPdfwPageSize',
	#superclass : 'Object',
	#instVars : [
		'width',
		'height'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwPageSize class >> a4 [
	"210 x 297 mm in points, to four decimals"
	^self width: 5952756 / 10000 height: 8418898 / 10000
]

{ #category : 'instance creation' }
GtPdfwPageSize class >> letter [
	^self width: 612 height: 792
]

{ #category : 'instance creation' }
GtPdfwPageSize class >> width: aWidth height: aHeight [
	^self new setWidth: aWidth height: aHeight
]

{ #category : 'comparing' }
GtPdfwPageSize >> = anObject [
	self == anObject ifTrue: [^true].
	self class = anObject class ifFalse: [^false].
	^width = anObject width and: [height = anObject height]
]

{ #category : 'printing' }
GtPdfwPageSize >> description [
	^((GtPdfwReal value: width) pdfBytes , ' x ' asByteArray
		, (GtPdfwReal value: height) pdfBytes) asString
]

{ #category : 'comparing' }
GtPdfwPageSize >> hash [
	^width hash bitXor: height hash
]

{ #category : 'accessing' }
GtPdfwPageSize >> height [
	^height
]

{ #category : 'writing' }
GtPdfwPageSize >> mediaBox [
	^GtPdfwArray withAll: 
			{GtPdfwReal value: 0.
			GtPdfwReal value: 0.
			GtPdfwReal value: width.
			GtPdfwReal value: height}
]

{ #category : 'printing' }
GtPdfwPageSize >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwPageSize >> setWidth: aWidth height: aHeight [
	width := aWidth.
	height := aHeight
]

{ #category : 'accessing' }
GtPdfwPageSize >> width [
	^width
]
