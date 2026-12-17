"
I am a kind of object named by its /Type alone.
"
Class {
	#name : 'GtPdfsTypeFeature',
	#superclass : 'GtPdfsObjectFeature',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsTypeFeature class >> type: aString [
	^self new setType: aString
]

{ #category : 'support' }
GtPdfsTypeFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfType: self
]

{ #category : 'accessing' }
GtPdfsTypeFeature >> entryKeys [
	^#('Type')
]

{ #category : 'testing' }
GtPdfsTypeFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesType: type
]

{ #category : 'accessing' }
GtPdfsTypeFeature >> name [
	^type
]

{ #category : 'accessing' }
GtPdfsTypeFeature >> pdfNames [
	^Array with: type
]

{ #category : 'initialization' }
GtPdfsTypeFeature >> setType: aString [
	type := aString
]
