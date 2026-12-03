"
I am the BI operator, which paints an inline image. The GtPdfiExpectedUnitWalk expects an image unit for me, or an image mask unit when the image dictionary has /IM or /ImageMask true; MuPDF never reports me.
"
Class {
	#name : 'GtPdfiInlineImageOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiInlineImageOperator class >> familyName [
	^'inline image'
]

{ #category : 'vocabulary' }
GtPdfiInlineImageOperator class >> operators [
	"INSTRUCTIONS §4.1: MuPDF never reports BI"
	^
	{self
		name: 'BI'
		description: 'paint an inline image (its dictionary entries, then its data)'
		operands: ''
		blockRole: GtPdfiNoBlockRole new
		reportedNames: #()}
]

{ #category : 'attribution' }
GtPdfiInlineImageOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk add: ((self isMask: anOperation)
				ifTrue: [GtPdfiUnitKind imageMask]
				ifFalse: [GtPdfiUnitKind image])
		owner: anOperation
]

{ #category : 'attribution' }
GtPdfiInlineImageOperator >> isMask: anOperation [
	"INSTRUCTIONS §7.5: an inline image is a mask when its dictionary has /IM true or /ImageMask true"
	^anOperation imageEntries anySatisfy: 
			[:each |
			((each key isName: 'IM') or: [each key isName: 'ImageMask'])
				and: [each value booleanOr: false]]
]

{ #category : 'operation types' }
GtPdfiInlineImageOperator >> operationClass [
	^GtPdfiInlineImageOperation
]
