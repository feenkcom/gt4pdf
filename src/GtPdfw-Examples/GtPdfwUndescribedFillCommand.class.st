"
I am a fill command whose description cannot be built. Examples use me to show that a compact write never asks a command for its description (WRITER.md §W4.4), while a readable write does (§W6.4).
"
Class {
	#name : 'GtPdfwUndescribedFillCommand',
	#superclass : 'GtPdfwFillCommand',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'accessing' }
GtPdfwUndescribedFillCommand >> description [
	^Error signal: 'The description of this command was built'
]
