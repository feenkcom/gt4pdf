"
I am the content stream of a form being written: its bytes and resource names. I am a pending object of the page of its first use and write the form object when that page ends.
"
Class {
	#name : 'GtPdfwFormContent',
	#superclass : 'Object',
	#instVars : [
		'form',
		'reference',
		'content',
		'resourceNames'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwFormContent class >> form: aForm reference: aReference [
	^self new setForm: aForm reference: aReference
]

{ #category : 'writing' }
GtPdfwFormContent >> appendContent: aByteArray [
	content nextPutAll: aByteArray
]

{ #category : 'accessing' }
GtPdfwFormContent >> contentBytes [
	^content contents
]

{ #category : 'accessing' }
GtPdfwFormContent >> contentSize [
	^content position
]

{ #category : 'accessing' }
GtPdfwFormContent >> kind [
	^'Form'
]

{ #category : 'printing' }
GtPdfwFormContent >> printOn: aStream [
	aStream
		nextPutAll: 'Form ';
		nextPutAll: reference pdfSummaryString;
		nextPutAll: ', ';
		print: content position;
		nextPutAll: ' content bytes'
]

{ #category : 'accessing' }
GtPdfwFormContent >> reference [
	^reference
]

{ #category : 'accessing' }
GtPdfwFormContent >> resourceNames [
	^resourceNames
]

{ #category : 'initialization' }
GtPdfwFormContent >> setForm: aForm reference: aReference [
	form := aForm.
	reference := aReference.
	content := WriteStream on: (ByteArray new: 1024).
	resourceNames := GtPdfwResourceNames new
]

{ #category : 'writing' }
GtPdfwFormContent >> stream [
	"WRITER.md §W5.5: a form's content stream is written by the rules of page content, with its own resources"
	^GtPdfwStream
		dictionary: ((GtPdfwDictionary new)
				at: 'Type' put: (GtPdfwName named: 'XObject');
				at: 'Subtype' put: (GtPdfwName named: 'Form');
				at: 'BBox' put: form boundingBox;
				at: 'Resources' put: resourceNames dictionary;
				yourself)
		data: content contents
		encoding: GtPdfwContentEncoding new
]

{ #category : 'writing' }
GtPdfwFormContent >> writeOn: aFileWriter [
	aFileWriter
		write: self stream
		as: reference
		kind: self kind
]
