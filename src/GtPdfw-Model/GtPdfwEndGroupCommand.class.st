"
I end the innermost open group and restore the graphics state saved by it.
"
Class {
	#name : 'GtPdfwEndGroupCommand',
	#superclass : 'GtPdfwCommand',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwEndGroupCommand >> description [
	^'end group'
]

{ #category : 'executing' }
GtPdfwEndGroupCommand >> executeOn: aTarget [
	aTarget executeEndGroup: self
]

{ #category : 'testing' }
GtPdfwEndGroupCommand >> isContent [
	^true
]

{ #category : 'nesting' }
GtPdfwEndGroupCommand >> nestingChange [
	^-1
]

{ #category : 'previewing' }
GtPdfwEndGroupCommand >> previewOn: aPreviewPainter [
	aPreviewPainter endGroup
]
