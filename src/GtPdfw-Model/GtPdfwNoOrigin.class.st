"
I am the origin of commands written directly in a script.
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
