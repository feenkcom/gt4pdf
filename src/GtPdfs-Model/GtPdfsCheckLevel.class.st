"
I am an evidence level that is made of checks: a file gives my level to a feature only when one of my checks verifies the feature and that check passed on the file (accepts:of:in:). Every other feature of the same file is exercised, not checked. verifiedText says what my checks verify.
"
Class {
	#name : 'GtPdfsCheckLevel',
	#superclass : 'GtPdfsEvidenceLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'testing' }
GtPdfsCheckLevel >> accepts: aRecord of: aFeature in: aCensus [
	"A check that verifies the feature in the file ran on the file during the example and passed"
	^self checks anySatisfy: 
			[:each |
			(each isPassedBy: aRecord) and: [aFeature isVerifiedBy: each in: aRecord]]
]

{ #category : 'accessing' }
GtPdfsCheckLevel >> checks [
	"The checks whose passing on a file this level counts"
	^self subclassResponsibility
]

{ #category : 'testing' }
GtPdfsCheckLevel >> isCheck [
	^true
]

{ #category : 'accessing' }
GtPdfsCheckLevel >> verifiedText [
	^'; ' join: (self checks collect: [:each | each verifiedText])
]

{ #category : 'testing' }
GtPdfsCheckLevel >> verifies: aFeature [
	"A check verifies only the features it compares; it only exercises the other features of the same file"
	^self checks anySatisfy: [:each | aFeature isVerifiedBy: each]
]
