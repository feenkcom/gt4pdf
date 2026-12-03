"
I am an object number read from the backend dump: the appearance object it reports for a rendered source. appearanceIn: answers a GtPdfiFormXObject for that object in a document; GtPdfiNoObjectNumber stands for an absent number.
"
Class {
	#name : 'GtPdfiObjectNumber',
	#superclass : 'Object',
	#instVars : [
		'number'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiObjectNumber class >> number: anInteger [
	^self new setNumber: anInteger
]

{ #category : 'comparing' }
GtPdfiObjectNumber >> = anObject [
	^self class = anObject class and: [number = anObject number]
]

{ #category : 'document' }
GtPdfiObjectNumber >> appearanceIn: aDocument [
	^GtPdfiFormXObject document: aDocument
		object: (aDocument table resolve: number)
]

{ #category : 'comparing' }
GtPdfiObjectNumber >> hash [
	^number hash
]

{ #category : 'testing' }
GtPdfiObjectNumber >> isPresent [
	^true
]

{ #category : 'accessing' }
GtPdfiObjectNumber >> number [
	^number
]

{ #category : 'accessing' }
GtPdfiObjectNumber >> numberOr: aDefault [
	^number
]

{ #category : 'printing' }
GtPdfiObjectNumber >> printOn: aStream [
	aStream print: number
]

{ #category : 'initialization' }
GtPdfiObjectNumber >> setNumber: anInteger [
	number := anInteger
]
