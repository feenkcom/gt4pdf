"
I am the request for the encoding of a content stream: compressed in compact mode, uncompressed in readable mode, and never compressed when empty. I cannot encode: I resolve to a GtPdfwResolvedEncoding before writing.
"
Class {
	#name : 'GtPdfwContentRequest',
	#superclass : 'GtPdfwStreamEncoding',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwContentRequest >> description [
	^'content requested: compressed in compact mode'
]

{ #category : 'encoding' }
GtPdfwContentRequest >> resolvedFor: aByteArray mode: aWriteMode [
	"WRITER.md §W4.4: an empty content stream is written empty in both modes"
	^aByteArray isEmpty
		ifTrue: [GtPdfwPlainEncoding new]
		ifFalse: [aWriteMode contentEncoding]
]
