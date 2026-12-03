"
I am the painting mode of a text event read from a page dump: fill, stroke, clip, clipStroke or invisible. I am abstract; subclasses answer the mode name and the unit kind of the glyphs of the event. Modes of the same class are equal.
"
Class {
	#name : 'GtPdfiTextMode',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'comparing' }
GtPdfiTextMode >> = anObject [
	^self class = anObject class
]

{ #category : 'comparing' }
GtPdfiTextMode >> hash [
	^self class hash
]

{ #category : 'accessing' }
GtPdfiTextMode >> name [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiTextMode >> printOn: aStream [
	aStream nextPutAll: self name
]

{ #category : 'attribution' }
GtPdfiTextMode >> unitKind [
	^self subclassResponsibility
]
