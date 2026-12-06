"
I am a numbered PDF object (N 0 obj ... endobj): a reference and its value.
"
Class {
	#name : 'GtPdfwIndirectObject',
	#superclass : 'GtPdfwSerializable',
	#instVars : [
		'reference',
		'value'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwIndirectObject class >> reference: aReference value: aValue [
	^self new setReference: aReference value: aValue
]

{ #category : 'writing' }
GtPdfwIndirectObject >> markWritten [
	value markWritten
]

{ #category : 'printing' }
GtPdfwIndirectObject >> pdfDisplayString [
	^String streamContents: 
			[:aStream |
			aStream
				nextPutAll: reference number printString , ' 0 obj';
				lf;
				nextPutAll: value pdfDisplayString;
				lf;
				nextPutAll: 'endobj';
				lf]
]

{ #category : 'accessing' }
GtPdfwIndirectObject >> reference [
	^reference
]

{ #category : 'initialization' }
GtPdfwIndirectObject >> setReference: aReference value: aValue [
	reference := aReference.
	value := aValue
]

{ #category : 'accessing' }
GtPdfwIndirectObject >> treeChildren [
	^{'value' -> value}
]

{ #category : 'accessing' }
GtPdfwIndirectObject >> value [
	^value
]

{ #category : 'writing' }
GtPdfwIndirectObject >> writeOn: aByteSink [
	aByteSink
		nextPutAscii: reference number printString , ' 0 obj';
		lf.
	value writeOn: aByteSink.
	aByteSink
		lf;
		nextPutAscii: 'endobj';
		lf
]
