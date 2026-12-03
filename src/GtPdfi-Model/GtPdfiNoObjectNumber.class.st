"
I stand for an object number that a backend dump leaves null, the appearance object number of an annotation source. I am not present, equal every other GtPdfiNoObjectNumber, resolve to the ifNone: block in an object table, and answer GtPdfiNoAppearance as appearance.
"
Class {
	#name : 'GtPdfiNoObjectNumber',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'comparing' }
GtPdfiNoObjectNumber >> = anObject [
	^self class = anObject class
]

{ #category : 'document' }
GtPdfiNoObjectNumber >> appearanceIn: aDocument [
	^GtPdfiNoAppearance new
]

{ #category : 'comparing' }
GtPdfiNoObjectNumber >> hash [
	^self class hash
]

{ #category : 'testing' }
GtPdfiNoObjectNumber >> isPresent [
	^false
]

{ #category : 'accessing' }
GtPdfiNoObjectNumber >> numberOr: aDefault [
	^aDefault
]

{ #category : 'printing' }
GtPdfiNoObjectNumber >> printOn: aStream [
	aStream nextPutAll: 'none'
]
