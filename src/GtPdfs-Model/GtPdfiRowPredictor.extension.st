Extension { #name : 'GtPdfiRowPredictor' }

{ #category : '*GtPdfs-Model' }
GtPdfiRowPredictor >> pdfsReaderStatus [
	^GtPdfsSupported source: (GtPdfsClassReference named: self class name)
]
