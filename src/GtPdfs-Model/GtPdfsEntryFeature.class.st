"
I am an entry of a dictionary of a type: a key such as /PageMode of the catalog.
"
Class {
	#name : 'GtPdfsEntryFeature',
	#superclass : 'GtPdfsKeyFeature',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsEntryFeature class >> type: aString key: anotherString [
	^self new setType: aString key: anotherString
]

{ #category : 'support' }
GtPdfsEntryFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfEntry: self
]

{ #category : 'testing' }
GtPdfsEntryFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesKey: key inType: type
]

{ #category : 'accessing' }
GtPdfsEntryFeature >> kindName [
	^'entry'
]

{ #category : 'accessing' }
GtPdfsEntryFeature >> name [
	^self entryName
]

{ #category : 'accessing' }
GtPdfsEntryFeature >> pdfNames [
	^Array with: key
]

{ #category : 'initialization' }
GtPdfsEntryFeature >> setType: aString key: anotherString [
	type := aString.
	key := anotherString
]
