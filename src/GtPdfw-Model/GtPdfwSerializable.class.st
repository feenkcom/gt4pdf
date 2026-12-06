"
I am the abstract superclass of everything that writes itself as PDF bytes: values, streams and indirect objects. I answer my bytes in readable or compact mode and show them in my PDF and Tree views.
"
Class {
	#name : 'GtPdfwSerializable',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'printing' }
GtPdfwSerializable >> displayStringOfBytes: aByteArray [
	"Bytes outside printable ASCII, other than LF, are shown as \xHH, as in the facts file"
	^String streamContents: 
			[:aStream |
			aByteArray do: 
					[:each |
					((each between: 16r20 and: 16r7E) or: [each = 10])
						ifTrue: [aStream nextPut: (Character value: each)]
						ifFalse: 
							[aStream
								nextPutAll: '\x';
								nextPutAll: (GtPdfwValue hexOf: each digits: 2)]]]
]

{ #category : 'views' }
GtPdfwSerializable >> gtPdfFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'PDF';
		question: 'Which bytes does this write into a PDF, in readable mode?';
		priority: 10;
		text: [self pdfDisplayString asRopedText glamorousCodeFont]
]

{ #category : 'views' }
GtPdfwSerializable >> gtTreeFor: aView [
	<gtView>
	self treeChildren isEmpty ifTrue: [^aView empty].
	^(aView columnedTree)
		title: 'Tree';
		question: 'Which values does this contain, nested as they are written?';
		priority: 20;
		items: [self treeChildren];
		children: [:each | each value treeChildren];
		expandUpTo: 1;
		column: 'Key'
			text: [:each | each key]
			width: 120;
		column: 'Value' text: [:each | each value pdfSummaryString];
		send: [:each | each value]
]

{ #category : 'writing' }
GtPdfwSerializable >> markWritten [
	
]

{ #category : 'writing' }
GtPdfwSerializable >> pdfBytes [
	^self pdfBytesIn: GtPdfwReadableMode new
]

{ #category : 'writing' }
GtPdfwSerializable >> pdfBytesIn: aWriteMode [
	| sink |
	sink := GtPdfwMemorySink mode: aWriteMode.
	self writeOn: sink.
	^sink contents
]

{ #category : 'printing' }
GtPdfwSerializable >> pdfDisplayString [
	^self displayStringOfBytes: self pdfBytes
]

{ #category : 'printing' }
GtPdfwSerializable >> pdfSummaryString [
	| text |
	text := self pdfDisplayString copyReplaceAll: String lf with: ' '.
	^text size > 80 ifTrue: [(text first: 80) , '…'] ifFalse: [text]
]

{ #category : 'printing' }
GtPdfwSerializable >> printOn: aStream [
	aStream
		nextPutAll: self class name;
		space;
		nextPutAll: self pdfSummaryString
]

{ #category : 'accessing' }
GtPdfwSerializable >> treeChildren [
	^#()
]

{ #category : 'writing' }
GtPdfwSerializable >> writeOn: aByteSink [
	self subclassResponsibility
]
