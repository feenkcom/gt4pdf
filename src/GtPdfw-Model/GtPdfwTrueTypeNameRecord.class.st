"
I am one record of the name table of a TrueType file, with its platform, encoding, language, name id and decoded string.
"
Class {
	#name : 'GtPdfwTrueTypeNameRecord',
	#superclass : 'Object',
	#instVars : [
		'platform',
		'encoding',
		'language',
		'nameId',
		'string'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTrueTypeNameRecord class >> platform: aPlatform encoding: anEncoding language: aLanguage nameId: aNameId string: aString [
	^self new
		setPlatform: aPlatform
		encoding: anEncoding
		language: aLanguage
		nameId: aNameId
		string: aString
]

{ #category : 'testing' }
GtPdfwTrueTypeNameRecord >> isMacRoman [
	^platform = 1 and: [encoding = 0]
]

{ #category : 'testing' }
GtPdfwTrueTypeNameRecord >> isWindowsUnicode [
	^platform = 3 and: [encoding = 1]
]

{ #category : 'testing' }
GtPdfwTrueTypeNameRecord >> isWindowsUnicodeEnglish [
	^self isWindowsUnicode and: [language = 16r409]
]

{ #category : 'accessing' }
GtPdfwTrueTypeNameRecord >> nameId [
	^nameId
]

{ #category : 'printing' }
GtPdfwTrueTypeNameRecord >> printOn: aStream [
	aStream
		nextPutAll: 'name ';
		print: nameId;
		nextPutAll: ': ';
		nextPutAll: string
]

{ #category : 'initialization' }
GtPdfwTrueTypeNameRecord >> setPlatform: aPlatform encoding: anEncoding language: aLanguage nameId: aNameId string: aString [
	platform := aPlatform.
	encoding := anEncoding.
	language := aLanguage.
	nameId := aNameId.
	string := aString
]

{ #category : 'accessing' }
GtPdfwTrueTypeNameRecord >> string [
	^string
]
