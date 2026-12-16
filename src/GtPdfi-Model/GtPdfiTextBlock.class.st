"
I am a text object of a content stream, the operations between BT and ET.
"
Class {
	#name : 'GtPdfiTextBlock',
	#superclass : 'GtPdfiBlock',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'building' }
GtPdfiTextBlock >> checkNestingIn: aBlockBuilder [
	aBlockBuilder rejectNestedOpener: opener
]

{ #category : 'accessing' }
GtPdfiTextBlock >> kindName [
	^'text block BT...ET'
]
