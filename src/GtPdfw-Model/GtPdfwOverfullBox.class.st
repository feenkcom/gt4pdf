"
I am the problem of a table row taller than a frame, placed alone and overflowing the page.
"
Class {
	#name : 'GtPdfwOverfullBox',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwOverfullBox >> statement [
	^'A table row does not fit in the frame and overflows the page: '
		, subject
]
