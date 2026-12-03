"
I am an executable known only by its command name, which the external process API looks up on the PATH. I answer that I exist and use my name as full name, so the mutool backend can use me where it expects a file reference.
"
Class {
	#name : 'GtPdfiExecutableOnPath',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'GtPdfi-Mutool',
	#package : 'GtPdfi-Mutool'
}

{ #category : 'instance creation' }
GtPdfiExecutableOnPath class >> name: aString [
	^self new setName: aString
]

{ #category : 'testing' }
GtPdfiExecutableOnPath >> exists [
	"Assumed: the process API finds the command on the PATH"
	^true
]

{ #category : 'accessing' }
GtPdfiExecutableOnPath >> fullName [
	^name
]

{ #category : 'printing' }
GtPdfiExecutableOnPath >> printOn: aStream [
	aStream nextPutAll: name
]

{ #category : 'initialization' }
GtPdfiExecutableOnPath >> setName: aString [
	name := aString
]
