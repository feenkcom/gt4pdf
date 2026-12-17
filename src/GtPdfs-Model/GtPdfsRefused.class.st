"
I am a feature the writer refuses with an error.
"
Class {
	#name : 'GtPdfsRefused',
	#superclass : 'GtPdfsSupportStatus',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsRefused class >> label [
	^'refused'
]

{ #category : 'accessing' }
GtPdfsRefused >> color [
	^Color red darker
]

{ #category : 'testing' }
GtPdfsRefused >> isRefused [
	^true
]
