"
I am a filter of a chain whose name no GtPdfi filter knows, such as /Crypt. I keep the /Filter value and answer a GtPdfiUnsupportedEncodingStream that names it.
"
Class {
	#name : 'GtPdfiUnsupportedFilter',
	#superclass : 'GtPdfiStreamFilter',
	#instVars : [
		'filterValue'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiUnsupportedFilter class >> filterValue: aValue [
	^self new setFilterValue: aValue
]

{ #category : 'decoding' }
GtPdfiUnsupportedFilter >> decode: aByteArray name: aString [
	^GtPdfiUnsupportedEncodingStream
		feature: 'filter ' , filterValue printString
]

{ #category : 'accessing' }
GtPdfiUnsupportedFilter >> filterValue [
	^filterValue
]

{ #category : 'printing' }
GtPdfiUnsupportedFilter >> printOn: aStream [
	aStream print: filterValue
]

{ #category : 'initialization' }
GtPdfiUnsupportedFilter >> setFilterValue: aValue [
	filterValue := aValue
]
