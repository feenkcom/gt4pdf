"
I keep no figures: every figure is built.
"
Class {
	#name : 'GtPdfwNoFigureCache',
	#superclass : 'GtPdfwFigureCachePolicy',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'caching' }
GtPdfwNoFigureCache >> captionedFiguresAt: aKey ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	^anAbsentBlock value
]

{ #category : 'accessing' }
GtPdfwNoFigureCache >> description [
	^'no figure cache'
]

{ #category : 'caching' }
GtPdfwNoFigureCache >> store: aCollectionOfCaptionedFigures at: aKey [
	
]
