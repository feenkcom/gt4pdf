"
I am an operation of the gs operator. I answer the ExtGState dictionary named by my operand in the resources, shown in my ExtGState view, and set the state fields whose entries it has (line width, cap, join, miter limit, dash, font and font size); a missing ExtGState sets none.
"
Class {
	#name : 'GtPdfiExtGStateOperation',
	#superclass : 'GtPdfiGraphicsStateOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiExtGStateOperation >> extGState [
	^source extGStateNamed: self nameOperand
]

{ #category : 'effects' }
GtPdfiExtGStateOperation >> fieldsSet [
	"INSTRUCTIONS §14.3: the fields of the entries its ExtGState has; a missing ExtGState sets none"
	| parameters |
	parameters := self extGState.
	^GtPdfiStateField extGStateFields
		select: [:each | parameters includesKey: each extGStateKey]
]

{ #category : 'views' }
GtPdfiExtGStateOperation >> gtExtGStateFor: aView [
	<gtView>
	^(aView forward)
		title: 'ExtGState';
		question: 'Which entries does the ExtGState dictionary applied by this operation contain?';
		priority: 3;
		object: [self extGState];
		view: #gtValueTreeFor:
]
