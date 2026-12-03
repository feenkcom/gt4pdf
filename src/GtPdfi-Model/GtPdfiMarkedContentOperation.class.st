"
I am an operation of a marked-content operator: MP, DP, BMC, BDC or EMC. I answer my tag and my properties: the second operand of DP and BDC, an inline dictionary or a name looked up in the /Properties resources, or an absent GtPdfiNull for the others.
"
Class {
	#name : 'GtPdfiMarkedContentOperation',
	#superclass : 'GtPdfiBlockDelimiterOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiMarkedContentOperation >> categoryNoun [
	^'marked content'
]

{ #category : 'views' }
GtPdfiMarkedContentOperation >> gtPropertiesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Properties';
		question: 'Which properties does this marked-content operation attach to its tag?';
		priority: 2;
		object: [self properties];
		view: #gtValueTreeFor:
]

{ #category : 'accessing' }
GtPdfiMarkedContentOperation >> properties [
	"INSTRUCTIONS §14.4: the second operand of DP and BDC; MP, BMC and EMC have none"
	operands size < 2 ifTrue: [^GtPdfiNull absent].
	^(operands at: 2) propertiesIn: source resources
]

{ #category : 'views' }
GtPdfiMarkedContentOperation >> summaryItems [
	^super summaryItems , {'Tag' -> self nameOperand}
]
