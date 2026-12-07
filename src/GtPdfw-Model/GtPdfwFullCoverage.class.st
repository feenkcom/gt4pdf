"
I cover every character the cmap of the face maps. I am the default of every face.
"
Class {
	#name : 'GtPdfwFullCoverage',
	#superclass : 'GtPdfwCharacterCoverage',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'testing' }
GtPdfwFullCoverage >> includes: aCharacter [
	^true
]

{ #category : 'printing' }
GtPdfwFullCoverage >> printOn: aStream [
	aStream nextPutAll: 'every character of the cmap'
]
