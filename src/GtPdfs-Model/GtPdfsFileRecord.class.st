"
I am what the census records of one file of an example: the facts of the file (GtPdfsFileFacts), shared by every example that wrote or read the same bytes. I do not keep the bytes. My subclasses say how the example used the file.
"
Class {
	#name : 'GtPdfsFileRecord',
	#superclass : 'Object',
	#instVars : [
		'facts'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'testing' }
GtPdfsFileRecord >> hasFindings [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfsFileRecord >> usage [
	^facts usage
]

{ #category : 'testing' }
GtPdfsFileRecord >> usesOperatorInPageContents: aString [
	^self usage usesOperatorInPageContents: aString
]
