"
I am any colour space other than DeviceGray, DeviceRGB and DeviceCMYK, known only by its name. I show no swatch.
"
Class {
	#name : 'GtPdfiOtherColorSpace',
	#superclass : 'GtPdfiColorSpace',
	#instVars : [
		'name'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiOtherColorSpace class >> named: aString [
	^self new setName: aString
]

{ #category : 'accessing' }
GtPdfiOtherColorSpace >> name [
	^name
]

{ #category : 'initialization' }
GtPdfiOtherColorSpace >> setName: aString [
	name := aString
]

{ #category : 'views' }
GtPdfiOtherColorSpace >> swatchElementOf: anArray [
	^self noSwatchElement
]
