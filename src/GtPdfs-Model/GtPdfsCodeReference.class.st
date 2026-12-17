"
I am a reference to the code a status or a limitation comes from. I know whether the code exists, so that renaming or removing it fails an example.
"
Class {
	#name : 'GtPdfsCodeReference',
	#superclass : 'Object',
	#instVars : [
		'className'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'sorting' }
GtPdfsCodeReference class >> sorted: aCollection [
	^(aCollection asSet asSortedCollection: [:a :b | a precedes: b]) asArray
]

{ #category : 'testing' }
GtPdfsCodeReference >> classExists [
	^Smalltalk globals hasClassNamed: className
]

{ #category : 'accessing' }
GtPdfsCodeReference >> className [
	^className
]

{ #category : 'accessing' }
GtPdfsCodeReference >> description [
	^self printString
]

{ #category : 'testing' }
GtPdfsCodeReference >> exists [
	^self subclassResponsibility
]

{ #category : 'testing' }
GtPdfsCodeReference >> includesMethod: aCompiledMethod [
	^self subclassResponsibility
]

{ #category : 'comparing' }
GtPdfsCodeReference >> precedes: aCodeReference [
	"By code point (COMMON §C1)"
	^GtPdfiValue string: self description precedes: aCodeReference description
]

{ #category : 'accessing' }
GtPdfsCodeReference >> spawnTarget [
	^self subclassResponsibility
]
