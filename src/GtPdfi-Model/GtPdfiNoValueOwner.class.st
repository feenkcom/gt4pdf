"
I am the owner of a value that no indirect object or trailer has adopted, set when a value is created or copied. My table is an empty GtPdfiObjectTable.
"
Class {
	#name : 'GtPdfiNoValueOwner',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoValueOwner >> printOn: aStream [
	aStream nextPutAll: 'no owner'
]

{ #category : 'accessing' }
GtPdfiNoValueOwner >> table [
	^GtPdfiObjectTable new
]
