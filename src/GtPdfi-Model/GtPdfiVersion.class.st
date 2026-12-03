"
I am a PDF version, major.minor, read from the %PDF-x.y header or from the version the backend reports. Versions with the same numbers are equal; GtPdfiNoVersion stands for an absent version.
"
Class {
	#name : 'GtPdfiVersion',
	#superclass : 'Object',
	#instVars : [
		'major',
		'minor'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiVersion class >> fromString: aString [
	^self major: (aString copyUpTo: $.) asNumber
		minor: (aString copyAfter: $.) asNumber
]

{ #category : 'instance creation' }
GtPdfiVersion class >> major: aMajor minor: aMinor [
	^self new setMajor: aMajor minor: aMinor
]

{ #category : 'comparing' }
GtPdfiVersion >> = anObject [
	^self class = anObject class
		and: [major = anObject major and: [minor = anObject minor]]
]

{ #category : 'comparing' }
GtPdfiVersion >> hash [
	^major hash bitXor: minor hash
]

{ #category : 'accessing' }
GtPdfiVersion >> major [
	^major
]

{ #category : 'accessing' }
GtPdfiVersion >> minor [
	^minor
]

{ #category : 'printing' }
GtPdfiVersion >> printOn: aStream [
	aStream
		print: major;
		nextPut: $.;
		print: minor
]

{ #category : 'initialization' }
GtPdfiVersion >> setMajor: aMajor minor: aMinor [
	major := aMajor.
	minor := aMinor
]
