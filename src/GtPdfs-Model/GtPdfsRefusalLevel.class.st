"
I am the evidence of a refused feature. A refused input writes no file, so the examples that show the refusal are declared (GtPdfsWriterSupport>>#declareRefusalExamples); I list those the census ran.
"
Class {
	#name : 'GtPdfsRefusalLevel',
	#superclass : 'GtPdfsEvidenceLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'evidence' }
GtPdfsRefusalLevel >> accepts: aRecord of: aFeature in: aCensus [
	^false
]

{ #category : 'evidence' }
GtPdfsRefusalLevel >> examplesOf: aFeature on: aSideSupport in: aCensus [
	"A refused feature writes no file: the examples that show the refusal are declared"
	^(aCensus examples select: 
			[:each |
			(aSideSupport refusalExamplesOf: aFeature)
				anySatisfy: [:reference | reference includesMethod: each method]])
		asArray
]

{ #category : 'accessing' }
GtPdfsRefusalLevel >> label [
	^'shows the refusal'
]
