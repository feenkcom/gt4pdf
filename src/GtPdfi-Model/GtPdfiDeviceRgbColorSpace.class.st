"
I am the DeviceRGB colour space: three components, used as they are for the swatch.
"
Class {
	#name : 'GtPdfiDeviceRgbColorSpace',
	#superclass : 'GtPdfiColorSpace',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiDeviceRgbColorSpace >> componentCount [
	^3
]

{ #category : 'accessing' }
GtPdfiDeviceRgbColorSpace >> name [
	^'DeviceRGB'
]

{ #category : 'converting' }
GtPdfiDeviceRgbColorSpace >> rgbOf: anArray [
	^anArray
]
