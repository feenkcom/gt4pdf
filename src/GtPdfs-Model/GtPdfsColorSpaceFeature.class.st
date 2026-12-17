"
I am a colour space family.
"
Class {
	#name : 'GtPdfsColorSpaceFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'family'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsColorSpaceFeature class >> family: aString [
	^self new setFamily: aString
]

{ #category : 'support' }
GtPdfsColorSpaceFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfColorSpace: self
]

{ #category : 'accessing' }
GtPdfsColorSpaceFeature >> family [
	^family
]

{ #category : 'testing' }
GtPdfsColorSpaceFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesColorSpace: family
]

{ #category : 'accessing' }
GtPdfsColorSpaceFeature >> kindName [
	^'colour space'
]

{ #category : 'accessing' }
GtPdfsColorSpaceFeature >> name [
	^family
]

{ #category : 'accessing' }
GtPdfsColorSpaceFeature >> pdfNames [
	^Array with: family
]

{ #category : 'initialization' }
GtPdfsColorSpaceFeature >> setFamily: aString [
	family := aString
]
