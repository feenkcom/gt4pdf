Extension { #name : 'GtPdfiImageFilter' }

{ #category : '*GtPdfs-Model' }
GtPdfiImageFilter class >> pdfsIsDecoded [
	^false
]

{ #category : '*GtPdfs-Model' }
GtPdfiImageFilter class >> pdfsReaderStatus [
	"The data of an image filter at the end of the filter chain stays encoded, without a finding"
	^GtPdfsKeptAsData source: (GtPdfsClassReference named: self name)
]
