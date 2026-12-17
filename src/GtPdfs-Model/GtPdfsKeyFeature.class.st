"
I am a feature named by a key of a dictionary type: an entry, or a name value of that key. I hold the type and the key.
"
Class {
	#name : 'GtPdfsKeyFeature',
	#superclass : 'GtPdfsFeature',
	#instVars : [
		'type',
		'key'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsKeyFeature >> entryKey [
	^key
]

{ #category : 'accessing' }
GtPdfsKeyFeature >> entryKeys [
	^Array with: key
]

{ #category : 'accessing' }
GtPdfsKeyFeature >> entryName [
	"The entry, such as 'Catalog /PageMode', also for a value of the entry"
	^type , ' /' , key
]

{ #category : 'census' }
GtPdfsKeyFeature >> isVerifiedBy: aCheck [
	^aCheck verifiesEntry: self entryName
]

{ #category : 'accessing' }
GtPdfsKeyFeature >> type [
	^type
]

{ #category : 'accessing' }
GtPdfsKeyFeature >> typeNames [
	^Array with: type
]
