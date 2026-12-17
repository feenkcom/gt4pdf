Extension { #name : 'GtPdfiXObjectOperator' }

{ #category : '*GtPdfs-Model' }
GtPdfiXObjectOperator >> pdfsIsComparedWithMutool [
	"MuPDF reports Do only for images, so a Do of a form is not compared"
	^false
]
