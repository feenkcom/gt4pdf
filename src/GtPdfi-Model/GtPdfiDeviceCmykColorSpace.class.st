"
I am the DeviceCMYK colour space: four components, shown as the RGB colour ((1-c)(1-k), (1-m)(1-k), (1-y)(1-k)).
"
Class {
	#name : 'GtPdfiDeviceCmykColorSpace',
	#superclass : 'GtPdfiColorSpace',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiDeviceCmykColorSpace >> componentCount [
	^4
]

{ #category : 'accessing' }
GtPdfiDeviceCmykColorSpace >> name [
	^'DeviceCMYK'
]

{ #category : 'converting' }
GtPdfiDeviceCmykColorSpace >> rgbOf: anArray [
	"INSTRUCTIONS §14.4: [c m y k] -> ((1-c)(1-k), (1-m)(1-k), (1-y)(1-k))"
	| black |
	black := 1 - anArray fourth.
	^Array
		with: (1 - anArray first) * black
		with: (1 - anArray second) * black
		with: (1 - anArray third) * black
]
