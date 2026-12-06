Extension { #name : 'GtPdfwExecution' }

{ #category : '*GtPdfw-Tools' }
GtPdfwExecution >> inspection [
	"WRITER.md §W10.4: the written bytes in GtPdfi, mapped to the commands"
	^GtPdfwInspection execution: self
]
