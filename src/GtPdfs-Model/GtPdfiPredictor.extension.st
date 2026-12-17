Extension { #name : 'GtPdfiPredictor' }

{ #category : '*GtPdfs-Model' }
GtPdfiPredictor >> pdfsReaderStatus [
	^GtPdfsNotSupported
		source: (GtPdfsMethodReference classSideOf: #GtPdfiPredictor
				selector: #forParameters:)
]
