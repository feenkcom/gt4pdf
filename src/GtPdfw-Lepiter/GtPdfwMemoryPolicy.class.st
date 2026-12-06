"
I decide whether an export measures the old space while it runs.
"
Class {
	#name : 'GtPdfwMemoryPolicy',
	#superclass : 'Object',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'views' }
GtPdfwMemoryPolicy >> gtSamplesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Memory';
		question: 'How large was the old space, and how much of it was free, at each point of the export?';
		priority: 10;
		items: [self samples];
		column: 'When' text: [:each | each label];
		column: 'Old space'
			text: [:each | each oldSpace]
			width: 120;
		column: 'Free'
			text: [:each | each freeOldSpace]
			width: 120
]

{ #category : 'printing' }
GtPdfwMemoryPolicy >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'measuring' }
GtPdfwMemoryPolicy >> sample: aLabel [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwMemoryPolicy >> samples [
	self subclassResponsibility
]
