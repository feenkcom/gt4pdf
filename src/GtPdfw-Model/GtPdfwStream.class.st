"
I am a PDF stream: a dictionary, data and an encoding that decides, with the write mode, whether the data is compressed. I am only ever the value of an indirect object.
"
Class {
	#name : 'GtPdfwStream',
	#superclass : 'GtPdfwSerializable',
	#instVars : [
		'dictionary',
		'data',
		'encoding'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwStream class >> dictionary: aDictionary data: aByteArray encoding: aStreamEncoding [
	^self new
		setDictionary: aDictionary
		data: aByteArray asByteArray
		encoding: aStreamEncoding
]

{ #category : 'accessing' }
GtPdfwStream >> data [
	^data
]

{ #category : 'accessing' }
GtPdfwStream >> dictionary [
	^dictionary
]

{ #category : 'printing' }
GtPdfwStream >> displayStringOfData: aByteArray [
	"Binary data is shown as hex, 32 bytes per line"
	(aByteArray
		allSatisfy: [:each | (each between: 16r20 and: 16r7E) or: [each = 10]])
			ifTrue: [^aByteArray asString].
	^String streamContents: 
			[:aStream |
			(1 to: aByteArray size by: 32) do: 
					[:start |
					(aByteArray copyFrom: start to: (start + 31 min: aByteArray size))
						do: [:each | aStream nextPutAll: (GtPdfwValue hexOf: each digits: 2)]]
				separatedBy: [aStream lf]]
]

{ #category : 'accessing' }
GtPdfwStream >> encoding [
	^encoding
]

{ #category : 'writing' }
GtPdfwStream >> markWritten [
	dictionary markWritten
]

{ #category : 'printing' }
GtPdfwStream >> pdfDisplayString [
	| resolved encoded |
	resolved := encoding resolvedFor: data mode: GtPdfwReadableMode new.
	encoded := resolved encode: data.
	^String streamContents: 
			[:aStream |
			aStream
				nextPutAll: (self
							displayStringOfBytes: (self writtenDictionaryFor: encoded encoding: resolved)
									pdfBytes);
				lf;
				nextPutAll: 'stream';
				lf;
				nextPutAll: (self displayStringOfData: encoded);
				lf;
				nextPutAll: 'endstream']
]

{ #category : 'initialization' }
GtPdfwStream >> setDictionary: aDictionary data: aByteArray encoding: aStreamEncoding [
	dictionary := aDictionary.
	data := aByteArray.
	encoding := aStreamEncoding
]

{ #category : 'accessing' }
GtPdfwStream >> treeChildren [
	^dictionary treeChildren
]

{ #category : 'writing' }
GtPdfwStream >> writeOn: aByteSink [
	| resolved encoded |
	resolved := encoding resolvedFor: data mode: aByteSink mode.
	encoded := resolved encode: data.
	(self writtenDictionaryFor: encoded encoding: resolved) writeOn: aByteSink.
	aByteSink
		lf;
		nextPutAscii: 'stream';
		lf;
		nextPutAll: encoded;
		lf;
		nextPutAscii: 'endstream'
]

{ #category : 'writing' }
GtPdfwStream >> writtenDictionaryFor: aByteArray encoding: aStreamEncoding [
	"WRITER.md §W4.2 rule 10: the stream's own keys, then /Length, then /Filter"
	| written |
	written := GtPdfwDictionary new.
	dictionary associationsDo: [:each | written at: each key put: each value].
	written at: 'Length' put: (GtPdfwInteger value: aByteArray size).
	aStreamEncoding addFilterTo: written.
	^written
]
