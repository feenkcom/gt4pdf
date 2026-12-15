"
I am the problem of a character that a face has no glyph for; the face's missing-glyph policy decides how it is shown (WRITER.md §W7.3).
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
	^'No glyph for '
		, (GtPdfwDescriptionText codePoint: self character asInteger) , ' in '
		, self postScriptName
]
