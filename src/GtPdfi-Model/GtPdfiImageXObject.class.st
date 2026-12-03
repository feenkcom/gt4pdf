"
I represent an image XObject with its /Width, /Height, /BitsPerComponent, /ColorSpace and /Filter. A Do of me stays a plain operation and expects one image unit, or an image mask unit when /ImageMask is true; with a soft mask or a stencil /Mask that unit sits between a clip image mask and a pop clip unit.
"
Class {
	#name : 'GtPdfiImageXObject',
	#superclass : 'GtPdfiXObject',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiImageXObject >> addExpectedUnitsOf: anOperation to: aWalk [
	"INSTRUCTIONS §7.5: MuPDF draws a masked image clipped by its mask: clipImageMask, the image, popClip, all owned by the Do"
	self isMasked
		ifTrue: 
			[aWalk add: GtPdfiUnitKind clipImageMask owner: anOperation.
			self addImageUnitOf: anOperation to: aWalk.
			aWalk add: GtPdfiUnitKind popClip owner: anOperation]
		ifFalse: [self addImageUnitOf: anOperation to: aWalk]
]

{ #category : 'attribution' }
GtPdfiImageXObject >> addImageUnitOf: anOperation to: aWalk [
	aWalk add: (self isImageMask
				ifTrue: [GtPdfiUnitKind imageMask]
				ifFalse: [GtPdfiUnitKind image])
		owner: anOperation
]

{ #category : 'content' }
GtPdfiImageXObject >> addInvocation: anOperation to: aBlockBuilder [
	aBlockBuilder add: anOperation
]

{ #category : 'querying' }
GtPdfiImageXObject >> addReachableObjectsTo: aSet [
	aSet add: object
]

{ #category : 'accessing' }
GtPdfiImageXObject >> bitsPerComponent [
	^(self dictionary resolvedAt: 'BitsPerComponent') integerOr: 0
]

{ #category : 'accessing' }
GtPdfiImageXObject >> colorSpace [
	^(self dictionary at: 'ColorSpace') shortDescription
]

{ #category : 'accessing' }
GtPdfiImageXObject >> filter [
	^(self dictionary at: 'Filter') shortDescription
]

{ #category : 'accessing' }
GtPdfiImageXObject >> height [
	^(self dictionary resolvedAt: 'Height') integerOr: 0
]

{ #category : 'testing' }
GtPdfiImageXObject >> isImage [
	^true
]

{ #category : 'testing' }
GtPdfiImageXObject >> isImageMask [
	^(self dictionary resolvedAt: 'ImageMask') booleanOr: false
]

{ #category : 'testing' }
GtPdfiImageXObject >> isMasked [
	"A soft mask (/SMask) or a stencil mask (/Mask as a stream); a /Mask array is colour-key masking and draws a plain image"
	^(self dictionary resolvedAt: 'SMask') isStream
		or: [(self dictionary resolvedAt: 'Mask') isStream]
]

{ #category : 'views' }
GtPdfiImageXObject >> summaryItems [
	^super summaryItems , 
			{'Width' -> self width.
			'Height' -> self height.
			'Bits per component' -> self bitsPerComponent.
			'Colour space' -> self colorSpace.
			'Filter' -> self filter.
			'Image mask' -> self isImageMask}
]

{ #category : 'accessing' }
GtPdfiImageXObject >> width [
	^(self dictionary resolvedAt: 'Width') integerOr: 0
]
