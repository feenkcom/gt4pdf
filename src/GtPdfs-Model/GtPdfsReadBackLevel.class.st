"
I am evidence of the writer: the bytes of a file that uses the feature were read by GtPdfi during the example. I am not a check: the reading may keep the feature as data.
"
Class {
	#name : 'GtPdfsReadBackLevel',
	#superclass : 'GtPdfsEvidenceLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'evidence' }
GtPdfsReadBackLevel >> accepts: aRecord of: aFeature in: aCensus [
	^aRecord isReadBack
]

{ #category : 'accessing' }
GtPdfsReadBackLevel >> label [
	^'read back by GtPdfi'
]
