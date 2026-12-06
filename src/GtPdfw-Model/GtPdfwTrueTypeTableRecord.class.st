"
I am one record of the table directory of a TrueType file: a tag, a checksum, an offset and a length.
"
Class {
	#name : 'GtPdfwTrueTypeTableRecord',
	#superclass : 'Object',
	#instVars : [
		'tag',
		'checksum',
		'offset',
		'length'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwTrueTypeTableRecord class >> tag: aString checksum: aChecksum offset: anOffset length: aLength [
	^self new
		setTag: aString
		checksum: aChecksum
		offset: anOffset
		length: aLength
]

{ #category : 'accessing' }
GtPdfwTrueTypeTableRecord >> checksum [
	^checksum
]

{ #category : 'accessing' }
GtPdfwTrueTypeTableRecord >> checksumString [
	^GtPdfwValue hexOf: checksum digits: 8
]

{ #category : 'accessing' }
GtPdfwTrueTypeTableRecord >> length [
	^length
]

{ #category : 'accessing' }
GtPdfwTrueTypeTableRecord >> offset [
	^offset
]

{ #category : 'printing' }
GtPdfwTrueTypeTableRecord >> printOn: aStream [
	aStream
		nextPutAll: tag;
		nextPutAll: ' table, ';
		print: length;
		nextPutAll: ' bytes at ';
		print: offset
]

{ #category : 'initialization' }
GtPdfwTrueTypeTableRecord >> setTag: aString checksum: aChecksum offset: anOffset length: aLength [
	tag := aString.
	checksum := aChecksum.
	offset := anOffset.
	length := aLength
]

{ #category : 'accessing' }
GtPdfwTrueTypeTableRecord >> tag [
	^tag
]
