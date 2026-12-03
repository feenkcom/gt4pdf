"
I am the fill or the stroke side of the colour in a graphics state. I know the two fields of that side, colour space and colour components, and answer the colour of a state as a GtPdfiColorValue.
"
Class {
	#name : 'GtPdfiColorSide',
	#superclass : 'Object',
	#instVars : [
		'name',
		'colorSpaceField',
		'colorField'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiColorSide class >> fill [
	^self
		name: 'fill'
		colorSpaceField: GtPdfiFillColorSpaceField new
		colorField: GtPdfiFillColorField new
]

{ #category : 'instance creation' }
GtPdfiColorSide class >> name: aString colorSpaceField: aField colorField: anotherField [
	^self new setName: aString colorSpaceField: aField colorField: anotherField
]

{ #category : 'instance creation' }
GtPdfiColorSide class >> stroke [
	^self
		name: 'stroke'
		colorSpaceField: GtPdfiStrokeColorSpaceField new
		colorField: GtPdfiStrokeColorField new
]

{ #category : 'accessing' }
GtPdfiColorSide >> colorIn: aGraphicsState [
	^GtPdfiColorValue
		colorSpaceName: (colorSpaceField valueIn: aGraphicsState)
		components: (colorField valueIn: aGraphicsState)
]

{ #category : 'accessing' }
GtPdfiColorSide >> fields [
	^Array with: colorSpaceField with: colorField
]

{ #category : 'accessing' }
GtPdfiColorSide >> name [
	^name
]

{ #category : 'printing' }
GtPdfiColorSide >> printOn: aStream [
	aStream
		nextPutAll: name;
		nextPutAll: ' colour'
]

{ #category : 'initialization' }
GtPdfiColorSide >> setName: aString colorSpaceField: aField colorField: anotherField [
	name := aString.
	colorSpaceField := aField.
	colorField := anotherField
]
