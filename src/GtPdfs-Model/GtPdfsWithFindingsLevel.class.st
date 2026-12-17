"
I am evidence that GtPdfi found problems in a file that uses the feature: the findings of the reading for the reader, the findings of reading the written file again for the writer.
"
Class {
	#name : 'GtPdfsWithFindingsLevel',
	#superclass : 'GtPdfsEvidenceLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'evidence' }
GtPdfsWithFindingsLevel >> accepts: aRecord of: aFeature in: aCensus [
	^aRecord hasFindings
]

{ #category : 'accessing' }
GtPdfsWithFindingsLevel >> label [
	^'with findings'
]
