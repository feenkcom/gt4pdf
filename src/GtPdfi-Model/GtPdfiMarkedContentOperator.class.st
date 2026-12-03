"
I am a marked-content operator: MP and DP mark a point, BMC and BDC begin a marked-content sequence and open its block, EMC ends it. My operations are GtPdfiMarkedContentOperation instances.
"
Class {
	#name : 'GtPdfiMarkedContentOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiMarkedContentOperator class >> familyName [
	^'marked content'
]

{ #category : 'vocabulary' }
GtPdfiMarkedContentOperator class >> operators [
	^
	{self name: 'MP' description: 'mark a point in the content' operands: 'tag'.
	self
		name: 'DP'
		description: 'mark a point in the content, with properties'
		operands: 'tag properties'.
	self
		name: 'BMC'
		description: 'begin a marked-content sequence'
		operands: 'tag'
		blockRole: (GtPdfiOpensBlock blockClass: GtPdfiMarkedContentBlock).
	self
		name: 'BDC'
		description: 'begin a marked-content sequence with properties'
		operands: 'tag properties'
		blockRole: (GtPdfiOpensBlock blockClass: GtPdfiMarkedContentBlock).
	self
		name: 'EMC'
		description: 'end the marked-content sequence'
		operands: ''
		blockRole: (GtPdfiClosesBlock openerNames: #('BMC' 'BDC'))}
]

{ #category : 'operation types' }
GtPdfiMarkedContentOperator >> operationClass [
	^GtPdfiMarkedContentOperation
]
