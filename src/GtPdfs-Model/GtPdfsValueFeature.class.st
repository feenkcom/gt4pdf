"
I am a name value of an entry of a dictionary of a type, such as /UseOutlines for /PageMode of the catalog.
"
Class {
	#name : 'GtPdfsValueFeature',
	#superclass : 'GtPdfsKeyFeature',
	#instVars : [
		'value'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsValueFeature class >> type: aString key: aKeyString value: aValueString [
	^self new setType: aString key: aKeyString value: aValueString
]

{ #category : 'support' }
GtPdfsValueFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfValue: self
]

{ #category : 'testing' }
GtPdfsValueFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesValue: value ofKey: key inType: type
]

{ #category : 'accessing' }
GtPdfsValueFeature >> kindName [
	^'value'
]

{ #category : 'accessing' }
GtPdfsValueFeature >> name [
	^type , ' /' , key , ' /' , value
]

{ #category : 'accessing' }
GtPdfsValueFeature >> pdfNames [
	^Array with: value
]

{ #category : 'initialization' }
GtPdfsValueFeature >> setType: aString key: aKeyString value: aValueString [
	type := aString.
	key := aKeyString.
	value := aValueString
]

{ #category : 'accessing' }
GtPdfsValueFeature >> value [
	^value
]
