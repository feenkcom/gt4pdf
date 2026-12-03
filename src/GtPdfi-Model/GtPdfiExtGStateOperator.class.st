"
I am the gs operator, which applies a graphics state parameter dictionary (ExtGState) of the resources. My operations are GtPdfiExtGStateOperation instances; MuPDF never reports gs, but reports a d when the ExtGState has a /D entry with two items.
"
Class {
	#name : 'GtPdfiExtGStateOperator',
	#superclass : 'GtPdfiGeneralGraphicsStateOperator',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'cross-check' }
GtPdfiExtGStateOperator >> addReportedNamesOf: anOperation to: aCollection [
	"INSTRUCTIONS §4.3, §7.6: MuPDF never reports gs, but reports a d when the ExtGState sets the dash pattern (/D, applied as in §7.4); its other entries report nothing"
	(anOperation extGState resolvedAt: 'D') items size = 2
		ifTrue: [aCollection add: 'd']
]

{ #category : 'interpreting' }
GtPdfiExtGStateOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter applyExtGState: anOperation
]

{ #category : 'accessing' }
GtPdfiExtGStateOperator >> operandMeanings [
	^#('name of the graphics state parameter dictionary in the resources')
]

{ #category : 'operation types' }
GtPdfiExtGStateOperator >> operationClass [
	^GtPdfiExtGStateOperation
]
