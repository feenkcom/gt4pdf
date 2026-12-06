"
I am a page template that draws no decorations.
"
Class {
	#name : 'GtPdfwPlainTemplate',
	#superclass : 'GtPdfwPageTemplate',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'decorations' }
GtPdfwPlainTemplate >> decorate: aLaidOutPage [
	^#()
]

{ #category : 'decorations' }
GtPdfwPlainTemplate >> decorateContentsPageLabelled: aString [
	^#()
]
