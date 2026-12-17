Extension { #name : 'GtPdfiDecodingFilter' }

{ #category : '*GtPdfs-Model' }
GtPdfiDecodingFilter class >> pdfsIsDecoded [
	^true
]

{ #category : '*GtPdfs-Model' }
GtPdfiDecodingFilter class >> pdfsReaderStatus [
	^GtPdfsSupported source: (GtPdfsClassReference named: self name)
]
