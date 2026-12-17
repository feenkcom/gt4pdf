Extension { #name : 'GtPdfiInlineImageOperation' }

{ #category : '*GtPdfs-Model' }
GtPdfiInlineImageOperation >> addToPdfsUsage: aDocumentUsage [
	super addToPdfsUsage: aDocumentUsage.
	aDocumentUsage addInlineImageEntries: self imageEntries
]
