"
I am an annotation whose dictionary is written directly in the /Annots array instead of being an indirect object. My object is the page object that holds me, so I am labelled by my /Annots index and my range is the range of my dictionary.
"
Class {
	#name : 'GtPdfiDirectAnnotation',
	#superclass : 'GtPdfiAnnotation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'printing' }
GtPdfiDirectAnnotation >> label [
	^kind , ' at /Annots index ' , annotsIndex printString
]

{ #category : 'printing' }
GtPdfiDirectAnnotation >> printOn: aStream [
	aStream
		nextPutAll: kind;
		space;
		nextPutAll: self subtype;
		nextPutAll: ' (direct, /Annots index ';
		print: annotsIndex;
		nextPut: $)
]

{ #category : 'accessing' }
GtPdfiDirectAnnotation >> range [
	"INSTRUCTIONS §5.5: a dictionary written directly in /Annots has no object of its own; its object is the page object that holds it"
	^dictionary range
]
