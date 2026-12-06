"
I am the bounds of something that draws nothing.
"
Class {
	#name : 'GtPdfwNoBounds',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoBounds >> corners [
	^#()
]

{ #category : 'transforming' }
GtPdfwNoBounds >> expandBy: aNumber [
	^self
]

{ #category : 'testing' }
GtPdfwNoBounds >> isEmpty [
	^true
]

{ #category : 'printing' }
GtPdfwNoBounds >> printOn: aStream [
	aStream nextPutAll: 'no bounds'
]
