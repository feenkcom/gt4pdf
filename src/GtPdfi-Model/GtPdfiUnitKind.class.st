"
I name the kind of a rendered unit: fillPath, strokePath, clipPath, clipStrokePath, the five glyph paints, image, imageMask, clipImageMask, shading or popClip. Two kinds are equal by name; I also answer the glyph paints of each text render mode.
"
Class {
	#name : 'GtPdfiUnitKind',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiUnitKind class >> all [
	^
	{self fillPath.
	self strokePath.
	self clipPath.
	self clipStrokePath.
	self glyphFill.
	self glyphStroke.
	self glyphClip.
	self glyphClipStroke.
	self glyphInvisible.
	self image.
	self imageMask.
	self clipImageMask.
	self shading.
	self popClip}
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> clipImageMask [
	^self named: 'clipImageMask'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> clipPath [
	^self named: 'clipPath'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> clipStrokePath [
	^self named: 'clipStrokePath'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> fillPath [
	^self named: 'fillPath'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> glyphClip [
	^self named: 'glyph:clip'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> glyphClipStroke [
	^self named: 'glyph:clipStroke'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> glyphFill [
	^self named: 'glyph:fill'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> glyphInvisible [
	^self named: 'glyph:invisible'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> glyphPaintsForRenderMode: aNumber [
	"INSTRUCTIONS §7.5: the paints of each text render mode, in the order MuPDF reports a text run (f15)"
	aNumber = 1 ifTrue: [^{self glyphStroke}].
	aNumber = 2
		ifTrue: 
			[^
			{self glyphFill.
			self glyphStroke}].
	aNumber = 3 ifTrue: [^{self glyphInvisible}].
	aNumber = 4
		ifTrue: 
			[^
			{self glyphFill.
			self glyphClip}].
	aNumber = 5
		ifTrue: 
			[^
			{self glyphStroke.
			self glyphClip}].
	aNumber = 6
		ifTrue: 
			[^
			{self glyphFill.
			self glyphStroke.
			self glyphClip}].
	aNumber = 7 ifTrue: [^{self glyphClip}].
	^{self glyphFill}
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> glyphStroke [
	^self named: 'glyph:stroke'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> image [
	^self named: 'image'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> imageMask [
	^self named: 'imageMask'
]

{ #category : 'private' }
GtPdfiUnitKind class >> named: aString [
	^self new setName: aString
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> popClip [
	^self named: 'popClip'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> shading [
	^self named: 'shading'
]

{ #category : 'instance creation' }
GtPdfiUnitKind class >> strokePath [
	^self named: 'strokePath'
]

{ #category : 'comparing' }
GtPdfiUnitKind >> = anObject [
	^self class = anObject class and: [name = anObject name]
]

{ #category : 'comparing' }
GtPdfiUnitKind >> hash [
	^name hash
]

{ #category : 'accessing' }
GtPdfiUnitKind >> name [
	^name
]

{ #category : 'printing' }
GtPdfiUnitKind >> printOn: aStream [
	aStream nextPutAll: name
]

{ #category : 'initialization' }
GtPdfiUnitKind >> setName: aString [
	name := aString
]
