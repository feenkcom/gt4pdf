"
I am the absent scan location of an indirect object that does not come from the scan, such as an object read from a backend dump or a missing object. I only print myself.
"
Class {
	#name : 'GtPdfiNoLocation',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiNoLocation >> printOn: aStream [
	aStream nextPutAll: 'no location (not in the scan)'
]
