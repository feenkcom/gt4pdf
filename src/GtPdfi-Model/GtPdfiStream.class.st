"
I represent a PDF stream value: its dictionary, its raw bytes and their range, and its decoded data or an undecoded stand-in with a reason. A diff compares my content first, then my dictionary key by key. My views show the decoded and raw data, the filters, and the encoded data of an image stream: the Image view decides from my filter chain, and decodes only for a backend stream, whose decoded data are image samples.
"
Class {
	#name : 'GtPdfiStream',
	#superclass : 'GtPdfiValue',
	#instVars : [
		'dictionary',
		'raw',
		'rawRange',
		'decoded'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiStream class >> dictionary: aDictionary raw: aByteArray rawRange: aRawRange decoded: aDecodedPart range: aRange [
	^self new
		setDictionary: aDictionary
		raw: aByteArray
		rawRange: aRawRange
		decoded: aDecodedPart
		range: aRange
]

{ #category : 'querying' }
GtPdfiStream >> at: aKey [
	^dictionary at: aKey
]

{ #category : 'enumerating' }
GtPdfiStream >> childValuesDo: aBlock [
	aBlock value: dictionary
]

{ #category : 'diff' }
GtPdfiStream >> comparedValue [
	"INSTRUCTIONS §8.2: after its content, a stream is compared key by key like its dictionary"
	^dictionary
]

{ #category : 'diff' }
GtPdfiStream >> contentBytes [
	^decoded ifDecoded: [:source | source bytes] ifUndecoded: [raw]
]

{ #category : 'diff' }
GtPdfiStream >> contentDescription [
	^self contentBytes size printString , ' bytes'
]

{ #category : 'scanning' }
GtPdfiStream >> decodeDeferredWith: aDecoder for: anObject to: aScanner [
	"PDF 32000-1 §7.3.10: the references of /Filter and /DecodeParms resolve in the table of my owner, which the scanner builds at the end of the scan"
	(aDecoder refersToObjects: dictionary) ifFalse: [^self].
	decoded := aDecoder
				decode: raw
				dictionary: dictionary
				name: (aScanner decodedNameOf: anObject number).
	decoded reportUndecodedFor: anObject to: aScanner
]

{ #category : 'querying' }
GtPdfiStream >> decodeFailureDo: aBlock [
	decoded decodeFailureDo: aBlock
]

{ #category : 'accessing' }
GtPdfiStream >> decoded [
	^decoded
]

{ #category : 'querying' }
GtPdfiStream >> decodedOr: aDefault [
	^decoded isDecoded ifTrue: [decoded] ifFalse: [aDefault]
]

{ #category : 'accessing' }
GtPdfiStream >> dictionary [
	^dictionary
]

{ #category : 'querying' }
GtPdfiStream >> dictionaryOrEmpty [
	^dictionary
]

{ #category : 'diff' }
GtPdfiStream >> diffStreamWith: aValue at: aPath in: anObjectDiff [
	^aValue diffStreamWithStream: self at: aPath in: anObjectDiff
]

{ #category : 'diff' }
GtPdfiStream >> diffStreamWithNonStream: aValue at: aPath in: anObjectDiff [
	^anObjectDiff compareNonStream: aValue withStream: self at: aPath
]

{ #category : 'diff' }
GtPdfiStream >> diffStreamWithStream: aStream at: aPath in: anObjectDiff [
	^anObjectDiff compareContentOf: aStream with: self at: aPath
]

{ #category : 'diff' }
GtPdfiStream >> diffWith: aValue at: aPath in: anObjectDiff [
	^dictionary diffWith: aValue at: aPath in: anObjectDiff
]

{ #category : 'copying' }
GtPdfiStream >> effectiveCopyWithScanned: aScannedValue [
	"§5.5: decoded bytes come from the backend when it has them, otherwise from the scan"
	^GtPdfiStream
		dictionary: dictionary copy
		raw: raw
		rawRange: rawRange
		decoded: (decoded isDecoded
				ifTrue: [decoded]
				ifFalse: [aScannedValue decodedOr: decoded])
		range: range
]

{ #category : 'querying' }
GtPdfiStream >> encodedImageData [
	"Only a backend stream comes here: its decoded bytes are the image samples, and its raw bytes are decrypted (MuPDF's raw stream applies the security handler), so the scanner's decoder gives the encoded image data"
	^GtPdfiStreamDecoder new
		decode: raw
		dictionary: dictionary
		name: 'encoded image data'
]

{ #category : 'views' }
GtPdfiStream >> gtDecodedFor: aView [
	<gtView>
	^(decoded ifDecoded: 
			[:source |
			(GtPdfiViewSupport isText: source bytes)
				ifTrue: 
					[GtPdfiViewSupport
						textOf: source bytes
						on: aView
						title: 'Decoded'
						priority: 25]
				ifFalse: 
					[GtPdfiViewSupport
						hexOf: source bytes
						on: aView
						title: 'Decoded'
						priority: 25]]
		ifUndecoded: 
			[GtPdfiViewSupport
				explanation: 'The stream is not decoded: ' , decoded reason
				on: aView
				title: 'Decoded'
				priority: 25])
		question: 'What is the decoded content of this stream, or why could it not be decoded?';
		yourself
]

{ #category : 'views' }
GtPdfiStream >> gtFiltersFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Filter' -> (dictionary at: 'Filter').
			'DecodeParms' -> (dictionary at: 'DecodeParms').
			'Length' -> (dictionary at: 'Length').
			'Raw bytes' -> raw size.
			'Decoded' -> decoded.
			'Decoded bytes' -> decoded size}]
		on: aView
		title: 'Filters'
		priority: 35)
		question: 'Which filters and decode parameters does this stream use, and how many bytes are raw and decoded?';
		yourself
]

{ #category : 'views' }
GtPdfiStream >> gtImageFor: aView [
	<gtView>
	^decoded
		ifEncodedImage: [:imageData | self imageView: aView of: [imageData]]
		ifNot: 
			[self imageFilterChain endsInImageFilter
				ifTrue: 
					[decoded
						ifDecoded: [:samples | self imageView: aView of: [self encodedImageData]]
						ifUndecoded: 
							[self imageView: aView
								explanation: 'The image data could not be decoded: ' , decoded reason]]
				ifFalse: 
					[self imageView: aView
						explanation: 'Only a stream whose last filter is an image filter (/DCTDecode, /CCITTFaxDecode, /JPXDecode or /JBIG2Decode) holds encoded image data.']]
]

{ #category : 'views' }
GtPdfiStream >> gtRawStreamFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		hexOf: raw
		on: aView
		title: 'Raw stream'
		priority: 30)
		question: 'What are the raw, undecoded bytes of this stream?';
		yourself
]

{ #category : 'querying' }
GtPdfiStream >> imageFilterChain [
	^GtPdfiStreamDecoder new filterChainIn: dictionary
]

{ #category : 'views' }
GtPdfiStream >> imageView: aView explanation: aString [
	^(GtPdfiViewSupport
		explanation: aString
		on: aView
		title: 'Image'
		priority: 40)
		question: 'What image does this stream show?';
		yourself
]

{ #category : 'views' }
GtPdfiStream >> imageView: aView of: aBlock [
	^(aView forward)
		title: 'Image';
		question: 'What image does this stream show?';
		priority: 40;
		object: aBlock;
		view: #gtImageFor:
]

{ #category : 'querying' }
GtPdfiStream >> includesKey: aKey [
	^dictionary includesKey: aKey
]

{ #category : 'testing' }
GtPdfiStream >> isStream [
	^true
]

{ #category : 'accessing' }
GtPdfiStream >> kindName [
	^'stream'
]

{ #category : 'copying' }
GtPdfiStream >> postCopy [
	super postCopy.
	dictionary := dictionary copy
]

{ #category : 'printing' }
GtPdfiStream >> printPdfOn: aStream [
	dictionary printPdfOn: aStream.
	aStream
		nextPutAll: ' stream (';
		print: raw size;
		nextPutAll: ' bytes)'
]

{ #category : 'accessing' }
GtPdfiStream >> raw [
	^raw
]

{ #category : 'accessing' }
GtPdfiStream >> rawRange [
	^rawRange
]

{ #category : 'scanning' }
GtPdfiStream >> reportUndecodedFor: anObject to: aScanner [
	decoded reportUndecodedFor: anObject to: aScanner
]

{ #category : 'initialization' }
GtPdfiStream >> setDictionary: aDictionary raw: aByteArray rawRange: aRawRange decoded: aDecodedPart range: aRange [
	self setRange: aRange.
	dictionary := aDictionary.
	raw := aByteArray.
	rawRange := aRawRange.
	decoded := aDecodedPart
]

{ #category : 'text map' }
GtPdfiStream >> toUnicodeTextMap [
	^GtPdfiCMapTextMap fromCMap: (self
				decodedOr: (GtPdfiDecodedStream bytes: #[] name: 'undecoded ToUnicode'))
]

{ #category : 'accessing' }
GtPdfiStream >> treeChildren [
	^dictionary treeChildren
]
