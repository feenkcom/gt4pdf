"
I am a kind of object, named by its /Type, given or implied by where the object is.
"
Class {
	#name : 'GtPdfsObjectFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'type'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'testing' }
GtPdfsObjectFeature >> isVerifiedBy: aCheck [
	^aCheck verifiesObjectType: type
]

{ #category : 'accessing' }
GtPdfsObjectFeature >> kindName [
	^'object'
]

{ #category : 'accessing' }
GtPdfsObjectFeature >> type [
	^type
]

{ #category : 'accessing' }
GtPdfsObjectFeature >> typeNames [
	^Array with: type
]
