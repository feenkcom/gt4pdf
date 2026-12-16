"
I am the abstract origin of a command, block or chapter: where it comes from. I give a summary that long-lived objects can keep.
"
Class {
	#name : 'GtPdfwOrigin',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'views' }
GtPdfwOrigin >> chainEntries [
	^
	{
	{'origin'.
	self description.
	self}}
]

{ #category : 'accessing' }
GtPdfwOrigin >> description [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwOrigin >> descriptionOfBlock: aFlowBlock line: anIndex [
	"The description of a command laid out from a line of aFlowBlock, which has me as its origin"
	^aFlowBlock descriptionAtLine: anIndex
]

{ #category : 'layout' }
GtPdfwOrigin >> forBlock: aFlowBlock line: anIndex [
	"WRITER.md §W6.7: the origin of the commands the layout makes for a line of aFlowBlock"
	^GtPdfwBlockOrigin block: aFlowBlock line: anIndex
]

{ #category : 'views' }
GtPdfwOrigin >> gtChainFor: aView [
	"WRITER.md §W11.3: the block, snippet and page are one click each"
	<gtView>
	^(aView columnedList)
		title: 'Chain';
		question: 'Which block, snippet and page does this origin lead to?';
		priority: 5;
		items: [self chainEntries];
		column: 'Step'
			text: [:each | each first]
			width: 70;
		column: 'Description' text: [:each | each second];
		send: [:each | each last]
]

{ #category : 'views' }
GtPdfwOrigin >> gtDescriptionFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Description';
		question: 'What does this origin say about where its command, block or chapter comes from?';
		priority: 10;
		text: [self description asRopedText]
]

{ #category : 'printing' }
GtPdfwOrigin >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'accessing' }
GtPdfwOrigin >> sourceChainEntries [
	"The chain entries of where a block with me as its origin was made from"
	^#()
]

{ #category : 'accessing' }
GtPdfwOrigin >> summary [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwOrigin >> summaryOfBlock: aFlowBlock line: anIndex [
	"WRITER.md §W6.7: the summary of a command laid out from a line of aFlowBlock, which has me as its origin"
	^GtPdfwOriginSummary kind: aFlowBlock kindName
		description: (self descriptionOfBlock: aFlowBlock line: anIndex)
]
