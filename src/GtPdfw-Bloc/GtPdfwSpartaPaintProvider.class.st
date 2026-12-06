"
I answer the paints of the recording canvas; gradients and box shadows are fallback features, surfaces keep their image.
"
Class {
	#name : 'GtPdfwSpartaPaintProvider',
	#superclass : 'SpartaPaintProvider',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'paints' }
GtPdfwSpartaPaintProvider >> boxShadow [
	canvas fallBack: 'a box shadow'.
	^super boxShadow
]

{ #category : 'paints' }
GtPdfwSpartaPaintProvider >> linearGradient [
	canvas fallBack: 'a linear gradient'.
	^super linearGradient
]

{ #category : 'paints' }
GtPdfwSpartaPaintProvider >> radialGradient [
	canvas fallBack: 'a radial gradient'.
	^super radialGradient
]

{ #category : 'paints' }
GtPdfwSpartaPaintProvider >> surface [
	^GtPdfwSpartaSurfacePaint new
]
