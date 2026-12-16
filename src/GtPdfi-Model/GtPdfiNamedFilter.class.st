"
I am an abstract standard filter of PDF 32000-1 §7.4, with its name, its decode parameters (the entry of /DecodeParms at its position, or an empty dictionary) and the next filter of the chain.
"
Class {
	#name : 'GtPdfiNamedFilter',
	#superclass : 'GtPdfiStreamFilter',
	#instVars : [
		'parameters',
		'next'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiNamedFilter class >> filterName [
	^self subclassResponsibility
]

{ #category : 'instance creation' }
GtPdfiNamedFilter class >> parameters: aDictionary next: aFilter [
	^self new setParameters: aDictionary next: aFilter
]

{ #category : 'accessing' }
GtPdfiNamedFilter >> filterName [
	^self class filterName
]

{ #category : 'accessing' }
GtPdfiNamedFilter >> next [
	^next
]

{ #category : 'accessing' }
GtPdfiNamedFilter >> parameters [
	^parameters
]

{ #category : 'printing' }
GtPdfiNamedFilter >> printOn: aStream [
	aStream
		nextPut: $/;
		nextPutAll: self filterName
]

{ #category : 'initialization' }
GtPdfiNamedFilter >> setParameters: aDictionary next: aFilter [
	parameters := aDictionary.
	next := aFilter
]
