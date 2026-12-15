"
I decide whether finished figures are kept between exports.
"
Class {
	#name : 'GtPdfwFigureCachePolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'caching' }
GtPdfwFigureCachePolicy >> captionedFiguresAt: aKey ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	"Captioned figures are associations figure -> caption string"
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwFigureCachePolicy >> description [
	self subclassResponsibility
]

{ #category : 'printing' }
GtPdfwFigureCachePolicy >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'caching' }
GtPdfwFigureCachePolicy >> store: aCollectionOfCaptionedFigures at: aKey [
	self subclassResponsibility
]
