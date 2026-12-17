Extension { #name : 'GtPdfiUnsupportedPredictor' }

{ #category : '*GtPdfs-Model' }
GtPdfiUnsupportedPredictor >> pdfsReaderStatus [
	^GtPdfsReportedUnsupported
		source: (GtPdfsMethodReference className: #GtPdfiUnsupportedEncodingStream
				selector: #reportUndecodedFor:to:)
]
