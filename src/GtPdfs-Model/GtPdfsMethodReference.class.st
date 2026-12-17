"
I am a reference to a method, instance or class side.
"
Class {
	#name : 'GtPdfsMethodReference',
	#superclass : 'GtPdfsCodeReference',
	#instVars : [
		'selector',
		'isClassSide'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsMethodReference class >> className: aSymbol selector: aSelector [
	^self new setClassName: aSymbol selector: aSelector isClassSide: false
]

{ #category : 'instance creation' }
GtPdfsMethodReference class >> classSideOf: aSymbol selector: aSelector [
	^self new setClassName: aSymbol selector: aSelector isClassSide: true
]

{ #category : 'instance creation' }
GtPdfsMethodReference class >> method: aCompiledMethod [
	^self new
		setClassName: aCompiledMethod methodClass instanceSide name
		selector: aCompiledMethod selector
		isClassSide: aCompiledMethod methodClass isClassSide
]

{ #category : 'comparing' }
GtPdfsMethodReference >> = anObject [
	^self class = anObject class and: 
			[className = anObject className
				and: [selector = anObject selector and: [isClassSide = anObject isClassSide]]]
]

{ #category : 'accessing' }
GtPdfsMethodReference >> behavior [
	| class |
	class := Smalltalk globals at: className.
	^isClassSide ifTrue: [class classSide] ifFalse: [class]
]

{ #category : 'testing' }
GtPdfsMethodReference >> exists [
	^self classExists and: [self behavior includesSelector: selector]
]

{ #category : 'comparing' }
GtPdfsMethodReference >> hash [
	^className hash bitXor: selector hash
]

{ #category : 'testing' }
GtPdfsMethodReference >> includesMethod: aCompiledMethod [
	^self exists and: 
			[aCompiledMethod methodClass == self behavior
				and: [aCompiledMethod selector = selector]]
]

{ #category : 'testing' }
GtPdfsMethodReference >> isClassSide [
	^isClassSide
]

{ #category : 'printing' }
GtPdfsMethodReference >> printOn: aStream [
	aStream nextPutAll: className.
	isClassSide ifTrue: [aStream nextPutAll: ' class'].
	aStream
		nextPutAll: '>>#';
		nextPutAll: selector
]

{ #category : 'accessing' }
GtPdfsMethodReference >> selector [
	^selector
]

{ #category : 'initialization' }
GtPdfsMethodReference >> setClassName: aSymbol selector: aSelector isClassSide: aBoolean [
	className := aSymbol asSymbol.
	selector := aSelector asSymbol.
	isClassSide := aBoolean
]

{ #category : 'accessing' }
GtPdfsMethodReference >> spawnTarget [
	^self exists ifTrue: [self behavior >> selector] ifFalse: [self]
]
