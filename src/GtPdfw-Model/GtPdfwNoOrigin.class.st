"
I am the origin of what is not made from a Lepiter snippet: commands written in a script, blocks made with the flow builder, page decorations and the table of contents.
"
Class {
	#name : 'GtPdfwNoOrigin',
	#superclass : 'GtPdfwOrigin',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoOrigin >> description [
	^'no origin: made directly in Smalltalk, not from a Lepiter snippet'
]

{ #category : 'accessing' }
GtPdfwNoOrigin >> summary [
	^GtPdfwOriginSummary kind: 'Smalltalk' description: self description
]
