"
I am a named destination as the document writer keeps it: its page reference and top.
"
Class {
	#name : 'GtPdfwDestination',
	#superclass : 'Object',
	#instVars : [
		'name',
		'pageReference',
		'top'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwDestination class >> name: aString pageReference: aReference top: aNumber [
	^self new setName: aString pageReference: aReference top: aNumber
]

{ #category : 'writing' }
GtPdfwDestination >> addTo: aNamesArray [
	aNamesArray
		add: (GtPdfwLiteralString destinationName: name);
		add: (GtPdfwArray withAll: 
						{pageReference.
						GtPdfwName named: 'XYZ'.
						GtPdfwInteger value: 0.
						GtPdfwReal value: top.
						GtPdfwInteger value: 0})
]

{ #category : 'accessing' }
GtPdfwDestination >> name [
	^name
]

{ #category : 'accessing' }
GtPdfwDestination >> pageReference [
	^pageReference
]

{ #category : 'comparing' }
GtPdfwDestination >> precedesOrEquals: aDestination [
	"WRITER.md §W5.6: names are sorted by their UTF-8 bytes, compared explicitly"
	| mine theirs |
	mine := name utf8Encoded.
	theirs := aDestination name utf8Encoded.
	1 to: (mine size min: theirs size)
		do: 
			[:index |
			(mine at: index) = (theirs at: index)
				ifFalse: [^(mine at: index) < (theirs at: index)]].
	^mine size <= theirs size
]

{ #category : 'printing' }
GtPdfwDestination >> printOn: aStream [
	aStream
		nextPutAll: (GtPdfwDescriptionText quoted: name);
		nextPutAll: ' on ';
		nextPutAll: pageReference pdfSummaryString;
		nextPutAll: ' top ';
		nextPutAll: (GtPdfwDescriptionText real: top)
]

{ #category : 'initialization' }
GtPdfwDestination >> setName: aString pageReference: aReference top: aNumber [
	name := aString.
	pageReference := aReference.
	top := aNumber
]

{ #category : 'accessing' }
GtPdfwDestination >> top [
	^top
]
