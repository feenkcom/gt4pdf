Extension { #name : 'GtPdfiOperation' }

{ #category : '*GtPdfs-Model' }
GtPdfiOperation >> addToPdfsUsage: aDocumentUsage [
	aDocumentUsage addOperator: self name
]
