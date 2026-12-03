"
I am the DeviceGray colour space: one component, shown as the grey with that value for red, green and blue.
"
Class {
	#name : 'GtPdfiDeviceGrayColorSpace',
	#superclass : 'GtPdfiColorSpace',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiDeviceGrayColorSpace >> componentCount [
	^1
]

{ #category : 'accessing' }
GtPdfiDeviceGrayColorSpace >> name [
	^'DeviceGray'
]

{ #category : 'converting' }
GtPdfiDeviceGrayColorSpace >> rgbOf: anArray [
	^Array
		with: anArray first
		with: anArray first
		with: anArray first
]
