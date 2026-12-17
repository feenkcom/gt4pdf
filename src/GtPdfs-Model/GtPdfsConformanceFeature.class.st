"
I am a PDF/A conformance, found in the pdfaid entries of the XMP metadata of a file.
"
Class {
	#name : 'GtPdfsConformanceFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'part',
		'level'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsConformanceFeature class >> part: aString level: anotherString [
	^self new setPart: aString level: anotherString
]

{ #category : 'support' }
GtPdfsConformanceFeature >> derivedStatusOn: aSideSupport [
	^aSideSupport statusOfConformance: self
]

{ #category : 'testing' }
GtPdfsConformanceFeature >> isUsedBy: aDocumentUsage [
	^aDocumentUsage usesConformancePart: part level: level
]

{ #category : 'accessing' }
GtPdfsConformanceFeature >> kindName [
	^'conformance'
]

{ #category : 'accessing' }
GtPdfsConformanceFeature >> name [
	^'PDF/A-' , part , level asLowercase
]

{ #category : 'initialization' }
GtPdfsConformanceFeature >> setPart: aString level: anotherString [
	part := aString.
	level := anotherString
]
