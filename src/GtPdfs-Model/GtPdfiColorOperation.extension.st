Extension { #name : 'GtPdfiColorOperation' }

{ #category : '*GtPdfs-Model' }
GtPdfiColorOperation >> addToPdfsUsage: aDocumentUsage [
	super addToPdfsUsage: aDocumentUsage.
	aDocumentUsage addColorSpaceName: self colorAfter colorSpaceName
]
