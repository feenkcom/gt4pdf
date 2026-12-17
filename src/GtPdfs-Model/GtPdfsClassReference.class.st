"
I am a reference to a class.
"
Class {
	#name : 'GtPdfsClassReference',
	#superclass : 'GtPdfsCodeReference',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsClassReference class >> named: aSymbol [
	^self new setClassName: aSymbol
]

{ #category : 'comparing' }
GtPdfsClassReference >> = anObject [
	^self class = anObject class and: [className = anObject className]
]

{ #category : 'testing' }
GtPdfsClassReference >> exists [
	^self classExists
]

{ #category : 'comparing' }
GtPdfsClassReference >> hash [
	^className hash
]

{ #category : 'testing' }
GtPdfsClassReference >> includesMethod: aCompiledMethod [
	"A method of the class or of one of its subclasses, on either side"
	^self classExists and: 
			[aCompiledMethod methodClass instanceSide
				includesBehavior: (Smalltalk globals at: className)]
]

{ #category : 'printing' }
GtPdfsClassReference >> printOn: aStream [
	aStream nextPutAll: className
]

{ #category : 'initialization' }
GtPdfsClassReference >> setClassName: aSymbol [
	className := aSymbol asSymbol
]

{ #category : 'accessing' }
GtPdfsClassReference >> spawnTarget [
	^self exists ifTrue: [Smalltalk globals at: className] ifFalse: [self]
]
