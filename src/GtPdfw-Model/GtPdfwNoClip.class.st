"
I am the clip of a group that does not clip.
"
Class {
	#name : 'GtPdfwNoClip',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoClip >> bounds [
	^GtPdfwNoBounds new
]

{ #category : 'previewing' }
GtPdfwNoClip >> clipOn: aCanvas during: aBlock [
	aBlock value
]

{ #category : 'printing' }
GtPdfwNoClip >> descriptionPart [
	^''
]

{ #category : 'printing' }
GtPdfwNoClip >> printOn: aStream [
	aStream nextPutAll: 'no clip'
]

{ #category : 'writing' }
GtPdfwNoClip >> writeOn: aPdfTarget [
	
]
