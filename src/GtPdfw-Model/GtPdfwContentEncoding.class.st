"
I am the encoding of content streams: compressed in compact mode, uncompressed in readable mode, and never compressed when empty. I resolve to another encoding before writing.
"
Class {
	#name : 'GtPdfwContentEncoding',
	#superclass : 'GtPdfwStreamEncoding',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwContentEncoding >> description [
	^'content: compressed in compact mode'
]

{ #category : 'encoding' }
GtPdfwContentEncoding >> resolvedFor: aByteArray mode: aWriteMode [
	"WRITER.md §W4.4: an empty content stream is written empty in both modes"
	^aByteArray isEmpty
		ifTrue: [GtPdfwPlainEncoding new]
		ifFalse: [aWriteMode contentEncoding]
]
