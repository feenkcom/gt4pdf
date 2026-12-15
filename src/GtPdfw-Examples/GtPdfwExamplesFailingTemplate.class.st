"
I am a page template that fails when it is asked for its frame, for the examples of an export that fails before its first command.
"
Class {
	#name : 'GtPdfwExamplesFailingTemplate',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'accessing' }
GtPdfwExamplesFailingTemplate >> frameHeight [
	^Error signal: 'The template fails'
]
