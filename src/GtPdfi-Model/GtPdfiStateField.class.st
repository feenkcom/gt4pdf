"
I am a field of the graphics state, such as the line width or the fill colour, used to tell which operations set or use a part of the state. I am abstract; subclasses answer the field name and its value in a graphics state. Fields of the same class are equal, and my class side answers the fill, stroke, line and ExtGState field groups.
"
Class {
	#name : 'GtPdfiStateField',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'fields' }
GtPdfiStateField class >> extGStateFields [
	"INSTRUCTIONS §7.4: the ExtGState entries gs applies"
	^self lineFields
		, (Array with: GtPdfiFontField new with: GtPdfiFontSizeField new)
]

{ #category : 'fields' }
GtPdfiStateField class >> fillFields [
	^Array with: GtPdfiFillColorSpaceField new with: GtPdfiFillColorField new
]

{ #category : 'fields' }
GtPdfiStateField class >> lineFields [
	^
	{GtPdfiLineWidthField new.
	GtPdfiLineCapField new.
	GtPdfiLineJoinField new.
	GtPdfiMiterLimitField new.
	GtPdfiDashField new}
]

{ #category : 'fields' }
GtPdfiStateField class >> strokeFields [
	^Array with: GtPdfiStrokeColorSpaceField new
		with: GtPdfiStrokeColorField new
]

{ #category : 'comparing' }
GtPdfiStateField >> = anObject [
	^self class = anObject class
]

{ #category : 'printing' }
GtPdfiStateField >> descriptionIn: aGraphicsState [
	^(self valueIn: aGraphicsState) gtDisplayString
]

{ #category : 'comparing' }
GtPdfiStateField >> hash [
	^self class hash
]

{ #category : 'comparing' }
GtPdfiStateField >> isEqualIn: aGraphicsState and: anotherGraphicsState [
	^(self valueIn: aGraphicsState) = (self valueIn: anotherGraphicsState)
]

{ #category : 'accessing' }
GtPdfiStateField >> name [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiStateField >> printOn: aStream [
	aStream nextPutAll: self name
]

{ #category : 'accessing' }
GtPdfiStateField >> valueIn: aGraphicsState [
	^self subclassResponsibility
]
