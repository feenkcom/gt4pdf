"
I am the subset of a font resource before the document is finished.
"
Class {
	#name : 'GtPdfwNoFontSubset',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoFontSubset >> bytes [
	^ByteArray new
]

{ #category : 'accessing' }
GtPdfwNoFontSubset >> glyphs [
	^#()
]

{ #category : 'views' }
GtPdfwNoFontSubset >> gtTablesFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Tables';
		question: 'Which tables, with which sizes, has the font subset written for this resource?';
		priority: 10;
		text: 
				['The subset is built when the document is finished; this resource has none yet.'
					asRopedText]
]

{ #category : 'printing' }
GtPdfwNoFontSubset >> printOn: aStream [
	aStream nextPutAll: 'no subset yet'
]
