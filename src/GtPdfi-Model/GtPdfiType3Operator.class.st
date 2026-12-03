"
I am a Type3 glyph operator: d0 sets the glyph width, d1 the glyph width and bounding box. My operations are plain GtPdfiOperation instances, and the interpreter does nothing for them.
"
Class {
	#name : 'GtPdfiType3Operator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiType3Operator class >> familyName [
	^'Type3'
]

{ #category : 'vocabulary' }
GtPdfiType3Operator class >> operators [
	^
	{self
		name: 'd0'
		description: 'set the glyph width of a Type3 glyph'
		operands: 'wx wy'.
	self
		name: 'd1'
		description: 'set the glyph width and bounding box of a Type3 glyph'
		operands: 'wx wy llx lly urx ury'}
]

{ #category : 'operation types' }
GtPdfiType3Operator >> operationClass [
	^GtPdfiOperation
]
