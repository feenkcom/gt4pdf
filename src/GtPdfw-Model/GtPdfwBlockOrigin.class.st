"
I am the origin of a command the layout made: the block and the line it was laid out from. The origin of the block says where the block came from, and gives my description and summary.
"
Class {
	#name : 'GtPdfwBlockOrigin',
	#superclass : 'GtPdfwOrigin',
	#instVars : [
		'block',
		'lineIndex'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwBlockOrigin class >> block: aFlowBlock line: anIndex [
	^self new setBlock: aFlowBlock line: anIndex
]

{ #category : 'accessing' }
GtPdfwBlockOrigin >> block [
	^block
]

{ #category : 'views' }
GtPdfwBlockOrigin >> chainEntries [
	^super chainEntries , (block chainEntriesAtLine: lineIndex)
		, block origin sourceChainEntries
]

{ #category : 'accessing' }
GtPdfwBlockOrigin >> description [
	^block origin descriptionOfBlock: block line: lineIndex
]

{ #category : 'views' }
GtPdfwBlockOrigin >> gtBlockFor: aView [
	<gtView>
	^(aView forward)
		title: 'Block';
		question: 'Which block was this command laid out from?';
		priority: 20;
		object: [block];
		view: #gtBlocksFor:
]

{ #category : 'accessing' }
GtPdfwBlockOrigin >> lineIndex [
	^lineIndex
]

{ #category : 'initialization' }
GtPdfwBlockOrigin >> setBlock: aFlowBlock line: anIndex [
	block := aFlowBlock.
	lineIndex := anIndex
]

{ #category : 'accessing' }
GtPdfwBlockOrigin >> summary [
	"WRITER.md §W6.7: refers to no block"
	^block origin summaryOfBlock: block line: lineIndex
]
