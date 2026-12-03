"
I am an abstract colour space, known by the name the content stream gives it. Subclasses give the component count and the conversion to RGB used for a swatch; named: answers DeviceGray, DeviceRGB or DeviceCMYK, or a GtPdfiOtherColorSpace that shows no swatch. Components of the wrong count, or that are not numbers, give no swatch.
"
Class {
	#name : 'GtPdfiColorSpace',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiColorSpace class >> deviceSpaces [
	^Array
		with: GtPdfiDeviceGrayColorSpace new
		with: GtPdfiDeviceRgbColorSpace new
		with: GtPdfiDeviceCmykColorSpace new
]

{ #category : 'instance creation' }
GtPdfiColorSpace class >> named: aString [
	"The colour space name is PDF data; the device spaces have a swatch, any other space has none"
	^self deviceSpaces detect: [:each | each name = aString]
		ifNone: [GtPdfiOtherColorSpace named: aString]
]

{ #category : 'accessing' }
GtPdfiColorSpace >> componentCount [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiColorSpace >> name [
	^self subclassResponsibility
]

{ #category : 'views' }
GtPdfiColorSpace >> noSwatchElement [
	^(BrLabel new)
		aptitude: BrGlamorousLabelAptitude;
		text: 'no swatch';
		yourself
]

{ #category : 'printing' }
GtPdfiColorSpace >> printOn: aStream [
	aStream nextPutAll: self name
]

{ #category : 'converting' }
GtPdfiColorSpace >> rgbOf: anArray [
	^self subclassResponsibility
]

{ #category : 'views' }
GtPdfiColorSpace >> swatchElementOf: anArray [
	"INSTRUCTIONS §14.4: the components clamped to 0..1; components that are not numbers (invalid PDF) give no swatch"
	| rgb |
	(anArray size = self componentCount
		and: [anArray allSatisfy: [:each | each isNumber]])
			ifFalse: [^self noSwatchElement].
	rgb := self rgbOf: (anArray collect: [:each | (each max: 0) min: 1]).
	^(BlElement new)
		size: 40 @ 16;
		background: (Color
					r: rgb first
					g: rgb second
					b: rgb third);
		border: (BlBorder paint: Color gray width: 1);
		yourself
]
