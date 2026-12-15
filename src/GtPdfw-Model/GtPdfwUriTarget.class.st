"
I am a link to a URI, written percent-encoded.
"
Class {
	#name : 'GtPdfwUriTarget',
	#superclass : 'GtPdfwLinkTarget',
	#instVars : [
		'uri'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwUriTarget class >> uri: aString [
	^self new setUri: aString
]

{ #category : 'writing' }
GtPdfwUriTarget >> addEntryTo: anAnnotationDictionary [
	anAnnotationDictionary at: 'A'
		put: ((GtPdfwDictionary new)
				at: 'S' put: (GtPdfwName named: 'URI');
				at: 'URI' put: (GtPdfwLiteralString uri: uri);
				yourself)
]

{ #category : 'printing' }
GtPdfwUriTarget >> description [
	"WRITER.md §W6.4: the URI as in its annotation, percent-encoded"
	^'to uri ' , (GtPdfwLiteralString percentEncoded: uri)
]

{ #category : 'writing' }
GtPdfwUriTarget >> registerWith: aDocumentWriter originSummary: anOriginSummary [
	
]

{ #category : 'initialization' }
GtPdfwUriTarget >> setUri: aString [
	uri := aString
]

{ #category : 'accessing' }
GtPdfwUriTarget >> uri [
	^uri
]
