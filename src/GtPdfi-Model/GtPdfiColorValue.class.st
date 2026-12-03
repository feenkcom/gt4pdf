"
I am a colour as the graphics state holds it: a colour space name and its components. I print as the name and the components and give a swatch element through the matching GtPdfiColorSpace.
"
Class {
	#name : 'GtPdfiColorValue',
	#superclass : 'Object',
	#instVars : [
		'colorSpaceName',
		'components'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiColorValue class >> colorSpaceName: aString components: anArray [
	^self new setColorSpaceName: aString components: anArray
]

{ #category : 'accessing' }
GtPdfiColorValue >> colorSpace [
	^GtPdfiColorSpace named: colorSpaceName
]

{ #category : 'accessing' }
GtPdfiColorValue >> colorSpaceName [
	^colorSpaceName
]

{ #category : 'accessing' }
GtPdfiColorValue >> components [
	^components
]

{ #category : 'printing' }
GtPdfiColorValue >> componentsDescription [
	^'[' , (' ' join: (components collect: [:each | each gtDisplayString]))
		, ']'
]

{ #category : 'printing' }
GtPdfiColorValue >> printOn: aStream [
	aStream
		nextPutAll: colorSpaceName;
		space;
		nextPutAll: self componentsDescription
]

{ #category : 'initialization' }
GtPdfiColorValue >> setColorSpaceName: aString components: anArray [
	colorSpaceName := aString.
	components := anArray
]

{ #category : 'views' }
GtPdfiColorValue >> swatchElement [
	^self colorSpace swatchElementOf: components
]
