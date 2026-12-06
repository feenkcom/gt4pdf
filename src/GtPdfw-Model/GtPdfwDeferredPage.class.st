"
I am a deferred page: my page object is written when I am added, and my resources, content and annotation array when I end at finish.
"
Class {
	#name : 'GtPdfwDeferredPage',
	#superclass : 'GtPdfwPage',
	#instVars : [
		'resourcesReference',
		'annotationsReference'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDeferredPage class >> size: aPageSize index: anInteger reference: aReference resourcesReference: aResourcesReference contentReference: aContentReference annotationsReference: anAnnotationsReference [
	^(self
		size: aPageSize
		index: anInteger
		reference: aReference
		contentReference: aContentReference)
			setResourcesReference: aResourcesReference
			annotationsReference: anAnnotationsReference
]

{ #category : 'accessing' }
GtPdfwDeferredPage >> annotationsReference [
	^annotationsReference
]

{ #category : 'writing' }
GtPdfwDeferredPage >> deferredPageDictionaryWithParent: aReference [
	"WRITER.md §W5.10: the page object is written at once and refers to its resources, content and annotations, written at finish"
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'Page');
		at: 'Parent' put: aReference;
		at: 'MediaBox' put: self pageSize mediaBox;
		at: 'Resources' put: resourcesReference;
		at: 'Contents' put: self contentReference;
		at: 'Annots' put: annotationsReference;
		yourself
]

{ #category : 'printing' }
GtPdfwDeferredPage >> printOn: aStream [
	aStream nextPutAll: 'deferred '.
	super printOn: aStream
]

{ #category : 'accessing' }
GtPdfwDeferredPage >> resourcesReference [
	^resourcesReference
]

{ #category : 'initialization' }
GtPdfwDeferredPage >> setResourcesReference: aResourcesReference annotationsReference: anAnnotationsReference [
	resourcesReference := aResourcesReference.
	annotationsReference := anAnnotationsReference
]

{ #category : 'writing' }
GtPdfwDeferredPage >> writeWith: aDocumentWriter [
	aDocumentWriter writeDeferredPage: self
]
