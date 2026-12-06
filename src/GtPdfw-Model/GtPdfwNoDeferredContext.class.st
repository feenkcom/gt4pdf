"
I am the deferred context of a target that writes nothing: page index 0 and empty labels.
"
Class {
	#name : 'GtPdfwNoDeferredContext',
	#superclass : 'GtPdfwDeferredContext',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNoDeferredContext >> destinationPageIndexOf: aName [
	^0
]

{ #category : 'accessing' }
GtPdfwNoDeferredContext >> labelTextOfPageIndex: anInteger [
	^''
]

{ #category : 'printing' }
GtPdfwNoDeferredContext >> printOn: aStream [
	aStream nextPutAll: 'no deferred context: page index 0, empty labels'
]
