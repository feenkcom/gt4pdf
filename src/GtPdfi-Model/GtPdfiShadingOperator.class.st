"
I am the sh operator, which paints a shading of the resources. The GtPdfiExpectedUnitWalk expects one shading unit for me; my operations are GtPdfiShadingOperation instances.
"
Class {
	#name : 'GtPdfiShadingOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiShadingOperator class >> familyName [
	^'shading'
]

{ #category : 'vocabulary' }
GtPdfiShadingOperator class >> operators [
	^
	{self
		name: 'sh'
		description: 'paint a shading of the resources'
		operands: 'name'}
]

{ #category : 'attribution' }
GtPdfiShadingOperator >> addExpectedUnitsOf: anOperation to: aWalk [
	aWalk add: GtPdfiUnitKind shading owner: anOperation
]

{ #category : 'operation types' }
GtPdfiShadingOperator >> operationClass [
	^GtPdfiShadingOperation
]
