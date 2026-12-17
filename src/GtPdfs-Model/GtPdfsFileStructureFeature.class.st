"
I am a fact of the file structure, such as a cross-reference stream or an incremental update, found by the scan of a file.
"
Class {
	#name : 'GtPdfsFileStructureFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'fact'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsFileStructureFeature class >> fact: aString [
	^self new setFact: aString
]

{ #category : 'support' }
GtPdfsFileStructureFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfFileStructure: self
]

{ #category : 'testing' }
GtPdfsFileStructureFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesFileStructure: fact
]

{ #category : 'testing' }
GtPdfsFileStructureFeature >> isVerifiedBy: aCheck [
	^aCheck verifiesFileStructure
]

{ #category : 'accessing' }
GtPdfsFileStructureFeature >> kindName [
	^'file structure'
]

{ #category : 'accessing' }
GtPdfsFileStructureFeature >> name [
	^fact
]

{ #category : 'initialization' }
GtPdfsFileStructureFeature >> setFact: aString [
	fact := aString
]
