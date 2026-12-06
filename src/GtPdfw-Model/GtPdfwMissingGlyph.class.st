"
I am the problem of a character that a face has no glyph for; it is shown as .notdef and keeps its text.
"
Class {
	#name : 'GtPdfwMissingGlyph',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwMissingGlyph class >> face: aFace character: aCharacter originSummary: anOriginSummary [
	^self subject: 
			{aFace postScriptName.
			aCharacter}
		originSummary: anOriginSummary
]

{ #category : 'accessing' }
GtPdfwMissingGlyph >> character [
	^subject second
]

{ #category : 'accessing' }
GtPdfwMissingGlyph >> postScriptName [
	^subject first
]

{ #category : 'accessing' }
GtPdfwMissingGlyph >> statement [
	| codePoint |
	codePoint := self character asInteger.
	^'No glyph for U+' , (GtPdfwValue hexOf: codePoint
				digits: (codePoint > 16rFFFF ifTrue: [6] ifFalse: [4]))
		, ' in ' , self postScriptName
]
