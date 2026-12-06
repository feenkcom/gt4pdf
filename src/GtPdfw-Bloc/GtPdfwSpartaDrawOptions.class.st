"
I am the draw options of the recording canvas: the alpha and the composition of a draw.
"
Class {
	#name : 'GtPdfwSpartaDrawOptions',
	#superclass : 'Object',
	#traits : 'TSpartaDrawOptions',
	#classTraits : 'TSpartaDrawOptions classTrait',
	#instVars : [
		'alpha',
		'composition'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwSpartaDrawOptions class >> default [
	^self new
]

{ #category : 'accessing' }
GtPdfwSpartaDrawOptions >> alpha [
	^alpha
]

{ #category : 'accessing' }
GtPdfwSpartaDrawOptions >> alpha: aNumber [
	alpha := aNumber
]

{ #category : 'antialiasing' }
GtPdfwSpartaDrawOptions >> antialiasDefault [
	
]

{ #category : 'antialiasing' }
GtPdfwSpartaDrawOptions >> antialiasGray [
	
]

{ #category : 'antialiasing' }
GtPdfwSpartaDrawOptions >> antialiasNone [
	
]

{ #category : 'antialiasing' }
GtPdfwSpartaDrawOptions >> antialiasSubpixel [
	
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeAdd [
	self composeOther: 'add'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeAtop [
	self composeOther: 'atop'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeClear [
	self composeOther: 'clear'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeColor [
	self composeOther: 'colour'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeColorBurn [
	self composeOther: 'colour burn'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeColorDodge [
	self composeOther: 'colour dodge'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeDarken [
	self composeOther: 'darken'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeDestAtop [
	self composeOther: 'destination atop'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeDestIn [
	self composeOther: 'destination in'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeDestOut [
	self composeOther: 'destination out'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeDestOver [
	self composeOther: 'destination over'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeDifference [
	self composeOther: 'difference'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeExclusion [
	self composeOther: 'exclusion'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeHardLight [
	self composeOther: 'hard light'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeHue [
	self composeOther: 'hue'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeIn [
	self composeOther: 'in'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeLighten [
	self composeOther: 'lighten'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeLuminosity [
	self composeOther: 'luminosity'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeMultiply [
	self composeOther: 'multiply'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeOther: aString [
	composition := GtPdfwSpartaOtherComposition named: aString
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeOut [
	self composeOther: 'out'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeOver [
	composition := GtPdfwSpartaOverComposition new
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeOverlay [
	self composeOther: 'overlay'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeSaturation [
	self composeOther: 'saturation'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeScreen [
	self composeOther: 'screen'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeSoftLight [
	self composeOther: 'soft light'
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeSource [
	composition := GtPdfwSpartaSourceComposition new
]

{ #category : 'composition' }
GtPdfwSpartaDrawOptions >> composeXor [
	self composeOther: 'xor'
]

{ #category : 'testing' }
GtPdfwSpartaDrawOptions >> featuresForAlpha: aNumber [
	^composition featuresForAlpha: aNumber
]

{ #category : 'initialization' }
GtPdfwSpartaDrawOptions >> initialize [
	super initialize.
	alpha := 1.
	composition := GtPdfwSpartaOverComposition new
]
