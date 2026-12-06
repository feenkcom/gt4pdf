"
I am the font a page builder writes text with: a face and a size.
"
Class {
	#name : 'GtPdfwFontChoice',
	#superclass : 'Object',
	#instVars : [
		'face',
		'size'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFontChoice class >> face: aFace size: aNumber [
	^self new setFace: aFace size: aNumber
]

{ #category : 'accessing' }
GtPdfwFontChoice >> face [
	^face
]

{ #category : 'accessing' }
GtPdfwFontChoice >> fontSize [
	^size
]

{ #category : 'glyph runs' }
GtPdfwFontChoice >> glyphRunFor: aString [
	^face glyphRunFor: aString size: size
]

{ #category : 'printing' }
GtPdfwFontChoice >> printOn: aStream [
	aStream
		print: face;
		space;
		nextPutAll: (GtPdfwDescriptionText real: size)
]

{ #category : 'initialization' }
GtPdfwFontChoice >> setFace: aFace size: aNumber [
	face := aFace.
	size := aNumber
]
