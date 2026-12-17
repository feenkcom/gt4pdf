Extension { #name : 'GtPdfiOperator' }

{ #category : '*GtPdfs-Model' }
GtPdfiOperator >> pdfsIsComparedWithMutool [
	"MuPDF reports no name for BI, for the double quote operator and for gs; SC and sc are reported as SCN and scn"
	^reportedNames notEmpty
]
