"
I close the current subpath (operator h).
"
Class {
	#name : 'GtPdfwCloseSegment',
	#superclass : 'GtPdfwPathSegment',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'previewing' }
GtPdfwCloseSegment >> addToSpartaPath: aPathBuilder [
	aPathBuilder close
]

{ #category : 'accessing' }
GtPdfwCloseSegment >> coordinates [
	^#()
]

{ #category : 'accessing' }
GtPdfwCloseSegment >> operator [
	^'h'
]

{ #category : 'accessing' }
GtPdfwCloseSegment >> points [
	^#()
]
