"
I represent a PDF stream value: its dictionary, its raw bytes and their range, and its decoded data or an undecoded stand-in with a reason. A diff compares my content first, then my dictionary key by key; my views show the decoded and raw data, the filters, and /DCTDecode data as an image.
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
	"Only JPEG data (/DCTDecode) can be shown without decoding the image samples"
	<gtView>
	((dictionary at: 'Filter') isName: 'DCTDecode')
		ifFalse: 
			[^(GtPdfiViewSupport
				explanation: 'Only streams with /Filter /DCTDecode are shown as an image; the other image formats need the backend to decode them.'
				on: aView
				title: 'Image'
				priority: 40)
				question: 'What image does this stream show?';
				yourself].
	^(aView explicit)
		title: 'Image';
		question: 'What image does this stream show?';
		priority: 40;
		stencil: 
				[(ImageReadWriter formFromStream: raw readStream) asElement
					asScrollableElement]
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
