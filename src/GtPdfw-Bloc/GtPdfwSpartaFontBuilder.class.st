"
I am the font builder of the recording canvas; fonts are built only for text drawn from strings, which is a fallback feature.
"
Class {
	#name : 'GtPdfwSpartaFontBuilder',
	#superclass : 'SpartaFontBuilder',
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'building' }
GtPdfwSpartaFontBuilder >> build [
	"Fonts are built only for text drawn from strings, which the recording canvas does not shape"
	canvas fallBack: 'text drawn from a string, not a text run'.
	^self
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> cursive [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> fantasy [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> fixed [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> monospace [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> named: aString [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> sansSerif [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> serif [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> special [
	
]

{ #category : 'families' }
GtPdfwSpartaFontBuilder >> variable [
	
]
