"
I cover only the characters I was given; the others count as missing although the font may draw them (WRITER.md §W7.2).
"
Class {
	#name : 'GtPdfwLimitedCoverage',
	#superclass : 'GtPdfwCharacterCoverage',
	#instVars : [
		'characters'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwLimitedCoverage class >> characters: aCollection [
	"A copy: the caller's collection may change later, the coverage of a face must not"
	^self new setCharacters: (Set withAll: aCollection)
]

{ #category : 'testing' }
GtPdfwLimitedCoverage >> includes: aCharacter [
	^characters includes: aCharacter
]

{ #category : 'printing' }
GtPdfwLimitedCoverage >> printOn: aStream [
	aStream
		print: characters size;
		nextPutAll: ' characters of the cmap'
]

{ #category : 'private' }
GtPdfwLimitedCoverage >> setCharacters: aSet [
	characters := aSet
]
