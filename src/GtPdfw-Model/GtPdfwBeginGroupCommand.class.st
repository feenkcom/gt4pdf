"
I begin a group: I save the graphics state, then apply a transform and a clip until the matching end group.
"
Class {
	#name : 'GtPdfwBeginGroupCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'transform',
		'clip'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwBeginGroupCommand class >> transform: aMatrix clip: aClip [
	^self new setTransform: aMatrix clip: aClip
]

{ #category : 'accessing' }
GtPdfwBeginGroupCommand >> bounds [
	^clip bounds
]

{ #category : 'accessing' }
GtPdfwBeginGroupCommand >> clip [
	^clip
]

{ #category : 'accessing' }
GtPdfwBeginGroupCommand >> description [
	"WRITER.md §W6.2: the matrix is always described, the identity included"
	^'group matrix ' , transform description , clip descriptionPart
]

{ #category : 'executing' }
GtPdfwBeginGroupCommand >> executeOn: aTarget [
	aTarget executeBeginGroup: self
]

{ #category : 'previewing' }
GtPdfwBeginGroupCommand >> highlightMatrixIn: aMatrix [
	"The clip, the bounds of a group, is in the group's own user space"
	^transform * aMatrix
]

{ #category : 'nesting' }
GtPdfwBeginGroupCommand >> innerNesting [
	^1
]

{ #category : 'testing' }
GtPdfwBeginGroupCommand >> isContent [
	^true
]

{ #category : 'nesting' }
GtPdfwBeginGroupCommand >> nestingChange [
	^1
]

{ #category : 'previewing' }
GtPdfwBeginGroupCommand >> previewOn: aPreviewPainter [
	aPreviewPainter drawGroup: self
]

{ #category : 'initialization' }
GtPdfwBeginGroupCommand >> setTransform: aMatrix clip: aClip [
	transform := aMatrix.
	clip := aClip
]

{ #category : 'accessing' }
GtPdfwBeginGroupCommand >> transform [
	^transform
]
