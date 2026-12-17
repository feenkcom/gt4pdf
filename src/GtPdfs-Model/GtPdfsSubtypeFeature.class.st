"
I am a kind of object named by its type and its subtype, such as an annotation, action or font type.
"
Class {
	#name : 'GtPdfsSubtypeFeature',
	#superclass : 'GtPdfsObjectFeature',
	#instVars : [
		'subtype'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsSubtypeFeature class >> type: aString subtype: anotherString [
	^self new setType: aString subtype: anotherString
]

{ #category : 'support' }
GtPdfsSubtypeFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfSubtype: self
]

{ #category : 'accessing' }
GtPdfsSubtypeFeature >> entryKeys [
	^#('Subtype')
]

{ #category : 'testing' }
GtPdfsSubtypeFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesType: type subtype: subtype
]

{ #category : 'accessing' }
GtPdfsSubtypeFeature >> name [
	^type , ' ' , subtype
]

{ #category : 'accessing' }
GtPdfsSubtypeFeature >> pdfNames [
	"The type of a dictionary is often implied by where it is; its subtype names it"
	^Array with: subtype
]

{ #category : 'initialization' }
GtPdfsSubtypeFeature >> setType: aString subtype: anotherString [
	type := aString.
	subtype := anotherString
]

{ #category : 'accessing' }
GtPdfsSubtypeFeature >> subtype [
	^subtype
]
