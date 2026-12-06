"
I am the source composition, which looks as drawing over only for opaque paints.
"
Class {
	#name : 'GtPdfwSpartaSourceComposition',
	#superclass : 'GtPdfwSpartaComposition',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'testing' }
GtPdfwSpartaSourceComposition >> featuresForAlpha: aNumber [
	"An opaque paint drawn with the source composition looks as drawn over"
	^aNumber >= 1
		ifTrue: [#()]
		ifFalse: [#('the source composition of a translucent paint')]
]
