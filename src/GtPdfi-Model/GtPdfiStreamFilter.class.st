"
I am an abstract step of the filter chain of a stream (PDF 32000-1 §7.4). The stream decoder builds the chain from /Filter and /DecodeParms; each step decodes its input and hands the result to the next step, and the last step, GtPdfiNoFilter, answers the decoded stream. endsInImageFilter tells, without decoding, whether the chain keeps encoded image data.
"
Class {
	#name : 'GtPdfiStreamFilter',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiStreamFilter class >> forValue: aValue parameters: aDictionary next: aFilter [
	| name |
	name := aValue nameOr: ''.
	^(self namedFilterClasses detect: [:each | each filterName = name]
		ifNone: [^GtPdfiUnsupportedFilter filterValue: aValue])
			parameters: aDictionary
			next: aFilter
]

{ #category : 'accessing' }
GtPdfiStreamFilter class >> namedFilterClasses [
	"PDF 32000-1 §7.4.1, Table 6: the standard filters, except /Crypt"
	^
	{GtPdfiAsciiHexFilter.
	GtPdfiAscii85Filter.
	GtPdfiLzwFilter.
	GtPdfiFlateFilter.
	GtPdfiRunLengthFilter.
	GtPdfiCcittFaxFilter.
	GtPdfiJbig2Filter.
	GtPdfiDctFilter.
	GtPdfiJpxFilter}
]

{ #category : 'decoding' }
GtPdfiStreamFilter >> decode: aByteArray name: aString [
	^self subclassResponsibility
]

{ #category : 'testing' }
GtPdfiStreamFilter >> endsInImageFilter [
	^false
]

{ #category : 'testing' }
GtPdfiStreamFilter >> isEndOfChain [
	^false
]

{ #category : 'decoding' }
GtPdfiStreamFilter >> keepEncodedImage: aByteArray codec: anImageFilter name: aString [
	"The output of an image filter is image samples, which GtPdfi does not produce: no filter can be applied after it"
	^GtPdfiUnsupportedEncodingStream
		feature: 'filter ' , self printString , ' after the image filter '
				, anImageFilter printString
]
