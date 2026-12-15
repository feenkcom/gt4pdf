"
I am the problem of a box that never splits and does not fit in a frame: a placeholder, a figure with its caption, a table row or a table header. It is placed alone and overflows the page.
"
Class {
	#name : 'GtPdfwOverfullBox',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwOverfullBox >> statement [
	^'A box does not fit in the frame and overflows the page: ' , subject
]
