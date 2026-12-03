"
I am a compatibility operator: BX opens and EX closes a compatibility section, in which unknown operators are ignored. My operations are GtPdfiBlockDelimiterOperation instances, but unlike q, BT or BMC the section does not form a top-level block in a diff.
"
Class {
	#name : 'GtPdfiCompatibilityOperator',
	#superclass : 'GtPdfiOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiCompatibilityOperator class >> familyName [
	^'compatibility'
]

{ #category : 'vocabulary' }
GtPdfiCompatibilityOperator class >> operators [
	^
	{self
		name: 'BX'
		description: 'begin a compatibility section (unknown operators are ignored)'
		operands: ''
		blockRole: (GtPdfiOpensBlock blockClass: GtPdfiCompatibilityBlock).
	self
		name: 'EX'
		description: 'end the compatibility section'
		operands: ''
		blockRole: (GtPdfiClosesBlock openerNames: #('BX'))}
]

{ #category : 'operation types' }
GtPdfiCompatibilityOperator >> operationClass [
	^GtPdfiBlockDelimiterOperation
]

{ #category : 'diff' }
GtPdfiCompatibilityOperator >> topLevelDepthChange [
	"INSTRUCTIONS §8.4.2: BX...EX does not form a top-level block"
	^0
]
