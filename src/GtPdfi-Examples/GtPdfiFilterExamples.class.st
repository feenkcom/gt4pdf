"
I am the examples of the stream filters: every filter on hand-made data, filter chains with direct and indirect decode parameters, the PNG and TIFF predictors with their row filters, bit depths and partial rows, LZW with /EarlyChange 0 and 1 and a full table, malformed data and parameters, damage a filter decodes around, image data kept encoded and their Image views, and small PDFs built here whose streams use them.
"
Class {
	#name : 'GtPdfiFilterExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiFilterExamples >> ascii85: aByteArray [
	"Four bytes as five digits, z for four zero bytes, a final partial group, a line feed after every 15 groups, and the ~> end marker"
	| stream |
	stream := WriteStream on: String new.
	1 to: aByteArray size
		by: 4
		do: 
			[:start |
			| group value |
			group := aByteArray copyFrom: start to: (start + 3 min: aByteArray size).
			value := group , (ByteArray new: 4 - group size) inject: 0
						into: [:sum :byte | sum * 256 + byte].
			(value = 0 and: [group size = 4])
				ifTrue: [stream nextPut: $z]
				ifFalse: 
					[(4 to: 4 - group size by: -1) do: 
							[:power |
							stream
								nextPut: (Character value: value // (85 raisedTo: power) \\ 85 + 33)]].
			start \\ 60 = 57 ifTrue: [stream nextPut: Character lf]].
	stream nextPutAll: '~>'.
	^stream contents asByteArray
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85AndFlateChain [
	<gtExample>
	| decoded |
	decoded := self decode: (self ascii85: (self deflate: self pageContents))
				with: '<< /Filter [/ASCII85Decode /FlateDecode] >>'.
	self assert: decoded isDecoded.
	self assert: decoded bytes equals: self pageContents.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85HelloWorld [
	<gtExample>
	| decoded |
	decoded := self decode: '87cURD]i,"Ebo80~>' asByteArray
				with: '<< /Filter /ASCII85Decode >>'.
	self assert: decoded isDecoded.
	self assert: decoded bytes equals: self helloWorld.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85Malformed [
	<gtExample>
	| cases |
	cases :=
			{'!!z!!~>' -> 'z at offset 2 is inside a group'.
			'!!!!!~x' -> '~ at offset 5 is not followed by >'.
			'uuuuu~>' -> 'the group ending at offset 4 is greater than 2^32 - 1'.
			'!!{~>' -> 'the byte 7B at offset 2 is not a base-85 digit'}.
	^cases collect: 
			[:each |
			| decoded |
			decoded := self decode: each key asByteArray
						with: '<< /Filter /ASCII85Decode >>'.
			self assert: decoded isDecoded not.
			self assert: decoded reason equals: 'ASCII85Decode failed: ' , each value.
			decoded]
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85SampleBytes [
	<gtExample>
	| encoded decoded |
	encoded := self ascii85: self sampleBytes.
	self assert: (encoded includes: Character lf asInteger).
	decoded := self decode: encoded with: '<< /Filter /ASCII85Decode >>'.
	self assert: decoded bytes equals: self sampleBytes.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85SingleFinalDigit [
	"A final group of one digit gives no byte. Like MuPDF, the decoder ignores it and keeps the bytes before it, with or without the ~> end marker, and records the problem"
	<gtExample>
	^
	{'87cURD]i,"Ebo80!~>'.
	'87cURD]i,"Ebo80!' , String cr , String lf}
			collect: 
				[:each |
				| decoded |
				decoded := self decode: each asByteArray
							with: '<< /Filter /ASCII85Decode >>'.
				self assert: decoded isDecoded.
				self assert: decoded bytes equals: self helloWorld.
				self assert: decoded problems asArray
					equals: #('ASCII85Decode: the final group has a single digit, which gives no byte and is ignored').
				decoded]
]

{ #category : 'support' }
GtPdfiFilterExamples >> ascii85SingleFinalDigitImageBytes [
	"An image whose ASCII85 data end after the last full group with one more digit and no ~> end marker, as some repaired files do"
	^self pdfWithObjects: 
			{'<< /Type /Catalog /Pages 2 0 R >>'.
			'<< /Type /Pages /Kids [3 0 R] /Count 1 >>'.
			'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /XObject << /Im1 4 0 R >> >> >>'.
			self
				streamWith: '/Type /XObject /Subtype /Image /Width 16 /Height 8 /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter [/ASCII85Decode /DCTDecode]'
				data: ((self ascii85: self jpegBytesInFullAscii85Groups) allButLast: 2)
						, ('!' , String cr , String lf) asByteArray}
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85SingleFinalDigitImageScan [
	<gtExample>
	| scan imageData |
	scan := GtPdfiScanner
				scan: (GtPdfiFile bytes: self ascii85SingleFinalDigitImageBytes
						name: 'single final ASCII85 digit').
	self assert: scan findings size equals: 1.
	self assert: scan findings first class
		equals: GtPdfiStreamDecodeFailedFinding.
	self assert: scan findings first subject equals: (scan table resolve: 4).
	self assert: scan findings first description
		equals: 'object 4: ASCII85Decode: the final group has a single digit, which gives no byte and is ignored'.
	imageData := (scan table resolve: 4) value decoded.
	self assert: imageData class equals: GtPdfiEncodedImageData.
	self assert: imageData bytes equals: self jpegBytesInFullAscii85Groups.
	self
		assert: (ImageReadWriter formFromStream: imageData bytes readStream) extent
		equals: 16 @ 8.
	^scan
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85Whitespace [
	"PDF 32000-1 §7.4.3: white-space characters are ignored, also inside a group and inside the end marker"
	<gtExample>
	| decoded |
	decoded := self
				decode: ('87cU RD]i,"Eb' , String lf , 'o80~ ' , String cr , '>')
						asByteArray
				with: '<< /Filter /ASCII85Decode >>'.
	self assert: decoded bytes equals: self helloWorld.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> ascii85ZeroAndPartialGroups [
	<gtExample>
	| encoded decoded |
	encoded := self ascii85: #[0 0 0 0 1 2 3].
	self assert: encoded asString equals: 'z!<N?~>'.
	decoded := self decode: encoded with: '<< /Filter /ASCII85Decode >>'.
	self assert: decoded bytes equals: #[0 0 0 0 1 2 3].
	^decoded
]

{ #category : 'support' }
GtPdfiFilterExamples >> asciiHex: aByteArray [
	"Upper and lower case digits, a space after every four bytes, and the > end marker"
	| stream |
	stream := WriteStream on: String new.
	aByteArray doWithIndex: 
			[:byte :index |
			| digits |
			digits := byte printStringBase: 16 length: 2 padded: true.
			stream
				nextPutAll: (index odd ifTrue: [digits] ifFalse: [digits asLowercase]).
			index \\ 4 = 0 ifTrue: [stream space]].
	stream nextPut: $>.
	^stream contents asByteArray
]

{ #category : 'examples' }
GtPdfiFilterExamples >> asciiHexHelloWorld [
	<gtExample>
	| decoded |
	decoded := self decode: '48656C6C6F 20576f726c6421>' asByteArray
				with: '<< /Filter /ASCIIHexDecode >>'.
	self assert: decoded isDecoded.
	self assert: decoded bytes equals: self helloWorld.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> asciiHexMalformed [
	<gtExample>
	| decoded |
	decoded := self decode: '4G>' asByteArray
				with: '<< /Filter /ASCIIHexDecode >>'.
	self assert: decoded isDecoded not.
	self assert: decoded reason
		equals: 'ASCIIHexDecode failed: the byte 47 at offset 1 is not a hexadecimal digit'.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> asciiHexOddFinalDigit [
	<gtExample>
	| decoded |
	decoded := self decode: '4 8
6>41' asByteArray
				with: '<< /Filter /ASCIIHexDecode >>'.
	self assert: decoded bytes equals: #[16r48 16r60].
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> asciiHexSampleBytes [
	<gtExample>
	| encoded decoded |
	encoded := self asciiHex: self sampleBytes.
	decoded := self decode: encoded with: '<< /Filter /ASCIIHexDecode >>'.
	self assert: decoded bytes equals: self sampleBytes.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> chainFailingInTheSecondFilter [
	<gtExample>
	| decoded |
	decoded := self decode: (self ascii85: 'not zlib data' asByteArray)
				with: '<< /Filter [/ASCII85Decode /FlateDecode] >>'.
	self assert: decoded isDecoded not.
	self assert: (decoded reason beginsWith: 'FlateDecode failed: ').
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> chainWithParametersOfTheSecondFilter [
	<gtExample>
	| samples encoded decoded |
	samples := self samples: 2 * 3 * 4 bits: 8.
	encoded := self
				asciiHex: (self lzw: (self
								pack: (self
										tiffDifferences: samples
										colors: 3
										bits: 8
										samplesPerRow: 12)
								bits: 8
								samplesPerRow: 12)
						earlyChange: 0).
	decoded := self decode: encoded
				with: '<< /Filter [/ASCIIHexDecode /LZWDecode] /DecodeParms [null << /EarlyChange 0 /Predictor 2 /Colors 3 /Columns 4 >>] >>'.
	self assert: decoded bytes equals: samples asByteArray.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> chainedStreamsByMutool [
	<gtExample>
	| backend document |
	backend := GtPdfiMutoolBackend rasterScale: 0.
	document := GtPdfiDocument
				bytes: self chainedStreamsBytes
				name: 'chained streams by mutool'
				backend: backend.
	backend isAvailable
		ifFalse: 
			[self assert: (document findingsOfClass: GtPdfiBackendFailedFinding) size
				equals: 1.
			^document].
	self assert: document dump repaired not.
	#(4 6) do: 
			[:each |
			self assert: (document dump table resolve: each) value decoded bytes
				equals: (document scan table resolve: each) value decoded bytes].
	self assert: document findings isEmpty.
	^document
]

{ #category : 'support' }
GtPdfiFilterExamples >> chainedStreamsBytes [
	"One page whose contents are ASCII85 and Flate, drawing a JPEG image in ASCII85 and DCT and a gray image in ASCIIHex and RunLength"
	^self pdfWithObjects: 
			{'<< /Type /Catalog /Pages 2 0 R >>'.
			'<< /Type /Pages /Kids [3 0 R] /Count 1 >>'.
			'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /XObject << /Im1 5 0 R /Im2 6 0 R >> >> /Contents 4 0 R >>'.
			self streamWith: '/Filter [/ASCII85Decode /FlateDecode]'
				data: (self ascii85: (self deflate: self pageContents)).
			self
				streamWith: '/Type /XObject /Subtype /Image /Width 16 /Height 8 /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter [/ASCII85Decode /DCTDecode]'
				data: (self ascii85: self jpegBytes).
			self
				streamWith: '/Type /XObject /Subtype /Image /Width 16 /Height 8 /ColorSpace /DeviceGray /BitsPerComponent 8 /Filter [/ASCIIHexDecode /RunLengthDecode]'
				data: (self asciiHex: (self runLength: self grayRamp))}
]

{ #category : 'examples' }
GtPdfiFilterExamples >> chainedStreamsDocument [
	<gtExample>
	| document |
	document := GtPdfiDocument
				bytes: self chainedStreamsBytes
				name: 'chained streams'
				backend: GtPdfiNoBackend new.
	self assert: document findings isEmpty.
	self assert: document pages first contents operationNames
		equals: #('q' 'cm' 'Do' 'Q' 'q' 'cm' 'Do' 'Q' 'rg' 're' 'f').
	^document
]

{ #category : 'examples' }
GtPdfiFilterExamples >> chainedStreamsImage [
	<gtExample>
	^(self chainedStreamsScan table resolve: 5) value
]

{ #category : 'examples' }
GtPdfiFilterExamples >> chainedStreamsScan [
	<gtExample>
	| scan image |
	scan := GtPdfiScanner
				scan: (GtPdfiFile bytes: self chainedStreamsBytes name: 'chained streams').
	self assert: scan findings isEmpty.
	self assert: (scan table resolve: 4) value decoded bytes
		equals: self pageContents.
	image := (scan table resolve: 5) value decoded.
	self assert: image codec class equals: GtPdfiDctFilter.
	self assert: image bytes equals: self jpegBytes.
	self assert: (scan table resolve: 6) value decoded bytes
		equals: self grayRamp.
	^scan
]

{ #category : 'examples' }
GtPdfiFilterExamples >> corpusImageStreams [
	"c05 has an image for every standard filter: without a backend, every stream decodes or keeps its image data encoded"
	<gtExample>
	| scan decodedSizes |
	scan := GtPdfiScanner
				scan: (GtPdfiFile bytes: (GtPdfiFileCorpus new bytesOf: 'c05-images.pdf')
						name: 'c05-images.pdf').
	self assert: scan findings isEmpty.
	self
		assert: ((#(5 6 15 18)
				collect: [:each | (scan table resolve: each) value decoded codec])
					collect: [:each | each printString])
		equals: #('/DCTDecode' '/DCTDecode' '/CCITTFaxDecode' '/CCITTFaxDecode').
	decodedSizes :=
			{8 -> 16.
			11 -> 32.
			13 -> 192.
			14 -> 32.
			16 -> 256.
			17 -> 32}.
	decodedSizes do: 
			[:each |
			self assert: (scan table resolve: each key) value decoded size
				equals: each value].
	^scan
]

{ #category : 'examples' }
GtPdfiFilterExamples >> damagedJpegImageView [
	"Pharo signals UnrecognizedImageFormatError, which is not an Error, for bytes it cannot read as an image"
	<gtExample>
	| imageData element |
	imageData := self decode: #[1 2 3 4]
				with: '<< /Subtype /Image /Filter /DCTDecode >>'.
	element := (imageData gtImageFor: GtPhlowView empty) stencilBuilder
				asElement.
	self assert: element text asString
		equals: 'GT cannot read these bytes as a JPEG: Image format is not recognized.'.
	^imageData
]

{ #category : 'support' }
GtPdfiFilterExamples >> decode: aByteArray with: aDictionaryString [
	^GtPdfiStreamDecoder new
		decode: aByteArray
		dictionary: (self dictionary: aDictionaryString)
		name: 'example stream'
]

{ #category : 'examples' }
GtPdfiFilterExamples >> decodeParametersPairedByForm [
	"PDF 32000-1 §7.3.8.2 asks for a /DecodeParms array with a filter array; like MuPDF and pdf.js, a dictionary pairs only with a single filter and an array only with a filter array, and otherwise the defaults apply"
	<gtExample>
	| rows dictionaryForArray arrayForName |
	rows := self deflate: #[2 1 2 3 2 1 1 1].
	dictionaryForArray := self decode: rows
				with: '<< /Filter [/FlateDecode] /DecodeParms << /Predictor 12 /Columns 3 >> >>'.
	self assert: dictionaryForArray bytes equals: #[2 1 2 3 2 1 1 1].
	arrayForName := self decode: rows
				with: '<< /Filter /FlateDecode /DecodeParms [<< /Predictor 12 /Columns 3 >>] >>'.
	self assert: arrayForName bytes equals: #[2 1 2 3 2 1 1 1].
	^
	{dictionaryForArray.
	arrayForName}
]

{ #category : 'support' }
GtPdfiFilterExamples >> deflate: aByteArray [
	| stream |
	stream := ZLibWriteStream on: (ByteArray new: aByteArray size).
	stream
		nextPutAll: aByteArray;
		close.
	^stream encodedStream contents
]

{ #category : 'support' }
GtPdfiFilterExamples >> dictionary: aString [
	^(GtPdfiObjectParser
		on: (GtPdfiFile bytes: aString asByteArray name: 'example dictionary'))
			parseValueAt: 0
]

{ #category : 'examples' }
GtPdfiFilterExamples >> emptyFilterArray [
	<gtExample>
	| decoded |
	decoded := self decode: 'raw data' asByteArray with: '<< /Filter [] >>'.
	self assert: decoded isDecoded.
	self assert: decoded bytes equals: 'raw data' asByteArray.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> encodedCcittImageParameters [
	<gtExample>
	| imageData |
	imageData := self encodedImageFilters second.
	self assert: ((imageData codec parameters at: 'K') integerOr: 0) equals: -1.
	self assert: ((imageData codec parameters at: 'Columns') integerOr: 0)
		equals: 16.
	^imageData
]

{ #category : 'examples' }
GtPdfiFilterExamples >> encodedImageFilters [
	<gtExample>
	| cases |
	cases :=
			{'/DCTDecode' -> GtPdfiDctFilter.
			'/CCITTFaxDecode /DecodeParms << /K -1 /Columns 16 >>'
				-> GtPdfiCcittFaxFilter.
			'/JPXDecode' -> GtPdfiJpxFilter.
			'/JBIG2Decode' -> GtPdfiJbig2Filter}.
	^cases collect: 
			[:each |
			| imageData |
			imageData := self decode: #[1 2 3 4]
						with: '<< /Subtype /Image /Filter ' , each key , ' >>'.
			self assert: imageData codec class equals: each value.
			self assert: imageData bytes equals: #[1 2 3 4].
			imageData]
]

{ #category : 'examples' }
GtPdfiFilterExamples >> encodedJpegImage [
	<gtExample>
	| imageData form |
	imageData := self decode: (self ascii85: self jpegBytes)
				with: '<< /Subtype /Image /Filter [/ASCII85Decode /DCTDecode] >>'.
	self assert: imageData isDecoded not.
	self assert: imageData class equals: GtPdfiEncodedImageData.
	self assert: imageData codec class equals: GtPdfiDctFilter.
	self assert: imageData bytes equals: self jpegBytes.
	self assert: imageData reason
		equals: 'image data kept encoded in /DCTDecode'.
	form := ImageReadWriter formFromStream: imageData bytes readStream.
	self assert: form extent equals: 16 @ 8.
	^imageData
]

{ #category : 'examples' }
GtPdfiFilterExamples >> encodedJpxImage [
	<gtExample>
	| imageData |
	imageData := self encodedImageFilters third.
	self assert: imageData codec printString equals: '/JPXDecode'.
	^imageData
]

{ #category : 'examples' }
GtPdfiFilterExamples >> filterAfterAnImageFilter [
	<gtExample>
	| decoded |
	decoded := self decode: #[1 2 3 4]
				with: '<< /Filter [/DCTDecode /FlateDecode] >>'.
	self assert: decoded feature
		equals: 'filter /FlateDecode after the image filter /DCTDecode'.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> flateMalformed [
	<gtExample>
	| deflated cases |
	deflated := self deflate: self helloWorld.
	cases :=
			{#[] -> 'the data are too short for a zlib header'.
			'not zlib' asByteArray -> 'the first two bytes are not a zlib header'.
			#[121 24 1 2 3]
				-> 'the zlib header names the compression method 9, not 8 (deflate)'.
			#[120 187 0 0 0 0 1 2 3] -> 'the zlib header asks for a preset dictionary'.
			(deflated first: 10) -> 'the compressed data end too early'.
			(deflated allButLast: 4)
				-> 'the Adler-32 checksum at the end is missing or wrong'.
			#[120 156 7 0 0] -> 'the compressed data are invalid'}.
	^cases collect: 
			[:each |
			| decoded |
			decoded := self decode: each key with: '<< /Filter /FlateDecode >>'.
			self assert: decoded isDecoded not.
			self assert: decoded reason equals: 'FlateDecode failed: ' , each value.
			decoded]
]

{ #category : 'support' }
GtPdfiFilterExamples >> flushLiteral: aCollection on: aStream [
	aCollection isEmpty ifTrue: [^self].
	aStream
		nextPut: aCollection size - 1;
		nextPutAll: aCollection asByteArray.
	aCollection removeAll
]

{ #category : 'support' }
GtPdfiFilterExamples >> grayRamp [
	"16 x 8 gray samples: every row a ramp of equal pairs, so that RunLengthDecode has literal and repeat runs"
	^((1 to: 128) collect: [:index | (index - 1) \\ 16 // 4 * 85]) asByteArray
]

{ #category : 'support' }
GtPdfiFilterExamples >> helloWorld [
	^'Hello World!' asByteArray
]

{ #category : 'support' }
GtPdfiFilterExamples >> imageViewTargetOf: aStream [
	^(aStream gtImageFor: GtPhlowView empty) object value
]

{ #category : 'support' }
GtPdfiFilterExamples >> imageViewTextOf: aStream [
	^(aStream gtImageFor: GtPhlowView empty) textBuilder value asString
]

{ #category : 'examples' }
GtPdfiFilterExamples >> imageViewsOfStreams [
	"The Image view of a stream decides from its filters; it decodes only the encoded image data of a backend stream, whose decoded bytes are the image samples and whose raw bytes the backend has decrypted"
	<gtExample>
	| sampled damaged encrypted failed content target |
	sampled := self
				stream: '<< /Subtype /Image /Filter [/ASCII85Decode /DCTDecode] >>'
				raw: (self ascii85: self jpegBytes)
				decoded: (GtPdfiDecodedStream bytes: (ByteArray new: 384)
						name: 'image samples').
	target := self imageViewTargetOf: sampled.
	self assert: target class equals: GtPdfiEncodedImageData.
	self assert: target bytes equals: self jpegBytes.
	damaged := self
				stream: '<< /Subtype /Image /Filter [/ASCII85Decode /DCTDecode] >>'
				raw: '!!{~>' asByteArray
				decoded: (GtPdfiDecodedStream bytes: (ByteArray new: 384)
						name: 'image samples').
	self
		assert: ((self imageViewTargetOf: damaged) gtImageFor: GtPhlowView empty)
				textBuilder value
				asString
		equals: 'The image data could not be decoded: ASCII85Decode failed: the byte 7B at offset 2 is not a base-85 digit'.
	encrypted := self
				stream: '<< /Subtype /Image /Filter /DCTDecode >>'
				raw: #[1 2 3 4]
				decoded: (GtPdfiUndecodedStream reason: 'the document is encrypted').
	self assert: (self imageViewTextOf: encrypted)
		equals: 'The image data could not be decoded: the document is encrypted'.
	failed := self
				stream: '<< /Subtype /Image /Filter [/ASCII85Decode /DCTDecode] >>'
				raw: '!!{~>' asByteArray
				decoded: (self decode: '!!{~>' asByteArray
						with: '<< /Filter [/ASCII85Decode /DCTDecode] >>').
	self assert: (self imageViewTextOf: failed)
		equals: 'The image data could not be decoded: ASCII85Decode failed: the byte 7B at offset 2 is not a base-85 digit'.
	content := self
				stream: '<< /Filter /FlateDecode >>'
				raw: #[1 2 3]
				decoded: (GtPdfiDecodedStream bytes: 'q Q' asByteArray name: 'contents').
	self assert: ((self imageViewTextOf: content)
				beginsWith: 'Only a stream whose last filter is an image filter').
	^
	{sampled.
	damaged.
	encrypted.
	failed.
	content}
]

{ #category : 'support' }
GtPdfiFilterExamples >> indirectFilterEntriesBytes [
	"Streams whose /Filter, /DecodeParms, the items of their arrays and a decode parameter are indirect, and a /DecodeParms that refers to no object"
	| rows |
	rows := self deflate: #[2 1 2 3 2 1 1 1].
	^self pdfWithObjects: 
			{'<< /Type /Catalog /Pages 2 0 R >>'.
			'<< /Type /Pages /Kids [] /Count 0 >>'.
			'<< /Predictor 12 /Columns 5 0 R >>'.
			'/FlateDecode'.
			'3'.
			self streamWith: '/Filter 4 0 R /DecodeParms 3 0 R' data: rows.
			self
				streamWith: '/Filter [/ASCIIHexDecode 4 0 R] /DecodeParms [null 3 0 R]'
				data: (self asciiHex: rows).
			self streamWith: '/Filter /FlateDecode /DecodeParms 9 0 R' data: rows}
]

{ #category : 'examples' }
GtPdfiFilterExamples >> indirectFilterEntriesScan [
	"PDF 32000-1 §7.3.10: the entries of a stream dictionary may be indirect; they resolve in the object table, as MuPDF and pdf.js resolve them"
	<gtExample>
	| scan |
	scan := GtPdfiScanner
				scan: (GtPdfiFile bytes: self indirectFilterEntriesBytes
						name: 'indirect filter entries').
	self assert: (scan table resolve: 6) value decoded bytes
		equals: #[1 2 3 2 3 4].
	self assert: (scan table resolve: 7) value decoded bytes
		equals: #[1 2 3 2 3 4].
	self assert: (scan findings collect: [:each | each class]) asArray
		equals: {GtPdfiStreamDecodeFailedFinding}.
	self assert: scan findings first subject equals: (scan table resolve: 8).
	self assert: scan findings first description
		equals: 'object 8: the /DecodeParms reference 9 0 R names no object'.
	^scan
]

{ #category : 'examples' }
GtPdfiFilterExamples >> invalidDecodeParameterValues [
	<gtExample>
	^
	{'/Filter /LZWDecode /DecodeParms << /EarlyChange 2 >>'
		-> 'LZWDecode failed: the decode parameter /EarlyChange 2 is not 0 or 1'.
	'/Filter /LZWDecode /DecodeParms << /EarlyChange /Yes >>'
		-> 'LZWDecode failed: the decode parameter /EarlyChange /Yes is not an integer'.
	'/Filter /FlateDecode /DecodeParms << /Predictor /Foo >>'
		-> 'the decode parameter /Predictor /Foo is not an integer'.
	'/Filter /FlateDecode /DecodeParms << /Predictor 12 /Columns 1.5 >>'
		-> ('the decode parameter /Columns ' , 1.5 printString
				, ' is not an integer').
	'/Filter /FlateDecode /DecodeParms << /Predictor 2 /Colors (3) >>'
		-> 'the decode parameter /Colors (3) is not an integer'}
			collect: 
				[:each |
				| decoded |
				decoded := self decode: (self deflate: #[0 1 2 3])
							with: '<< ' , each key , ' >>'.
				self assert: decoded isDecoded not.
				self assert: decoded reason equals: each value.
				decoded]
]

{ #category : 'examples' }
GtPdfiFilterExamples >> invalidPredictorParameters [
	<gtExample>
	| decoded |
	decoded := self decode: (self deflate: #[1 2 3 4])
				with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 2 /BitsPerComponent 3 >> >>'.
	self assert: decoded isDecoded not.
	self assert: decoded reason
		equals: 'the TIFF predictor (1 columns, 1 colors, 3 bits) has invalid parameters'.
	^decoded
]

{ #category : 'support' }
GtPdfiFilterExamples >> jpegBytes [
	"A 16 x 8 JPEG, blue on the left and orange on the right"
	| form stream |
	form := Form extent: 16 @ 8 depth: 32.
	form fillColor: Color orange.
	form getCanvas fillRectangle: (0 @ 0 extent: 8 @ 8) color: Color blue.
	stream := WriteStream on: ByteArray new.
	PluginBasedJPEGReadWriter putForm: form onStream: stream.
	^stream contents
]

{ #category : 'support' }
GtPdfiFilterExamples >> jpegBytesInFullAscii85Groups [
	"Two zero bytes after the end of the JPEG fill its last group of four bytes"
	^self jpegBytes , (ByteArray new: (4 - (self jpegBytes size \\ 4)) \\ 4)
]

{ #category : 'support' }
GtPdfiFilterExamples >> lzw: aByteArray earlyChange: anInteger [
	^(GtPdfiLzwExampleEncoder earlyChange: anInteger) encode: aByteArray
]

{ #category : 'examples' }
GtPdfiFilterExamples >> lzwEarlyChange [
	<gtExample>
	| data encoder late early decoded |
	data := self noiseBytes: 12000.
	encoder := GtPdfiLzwExampleEncoder earlyChange: 0.
	late := encoder encode: data.
	self assert: (encoder codes collect: [:each | each value]) asSet
		equals: #(9 10 11 12) asSet.
	self assert: (encoder codes select: [:each | each key = 256]) size
		equals: 2.
	early := self lzw: data earlyChange: 1.
	self assert: early ~= late.
	decoded := self decode: late
				with: '<< /Filter /LZWDecode /DecodeParms << /EarlyChange 0 >> >>'.
	self assert: decoded bytes equals: data.
	self assert: (self decode: early with: '<< /Filter /LZWDecode >>') bytes
		equals: data.
	self assert: (self decode: late with: '<< /Filter /LZWDecode >>') reason
		equals: 'LZWDecode failed: the code 788 is not in the table, which has 513 entries'.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> lzwFullTableWithoutClear [
	"PDF 32000-1 §7.4.4.2: a full table takes no more entries until a clear code. An LZW encoder written independently of GtPdfi produces the same 17781 bytes for these data, with the same last eight"
	<gtExample>
	| data encoder encoded decoded |
	data := self noiseBytes: 30000.
	encoder := GtPdfiLzwExampleEncoder earlyChange: 1 clearsFullTable: false.
	encoded := encoder encode: data.
	self assert: (encoder codes select: [:each | each key = 256]) size
		equals: 1.
	self assert: encoded size equals: 17781.
	self assert: (encoded last: 8) equals: #[53 66 22 102 128 0 32 32].
	decoded := self decode: encoded with: '<< /Filter /LZWDecode >>'.
	self assert: decoded bytes equals: data.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> lzwMalformed [
	<gtExample>
	| decoded |
	decoded := self decode: #[2r10000000 2r01001011 2r00000000]
				with: '<< /Filter /LZWDecode >>'.
	self assert: decoded reason
		equals: 'LZWDecode failed: the code 300 is not in the table, which has 258 entries'.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> lzwSpecificationExample [
	"PDF 32000-1 §7.4.4.2: the example of the LZW codes 256 45 258 258 65 259 66 257"
	<gtExample>
	| encoded decoded |
	encoded := #[16r80 16r0B 16r60 16r50 16r22 16r0C 16r0C 16r85 16r01].
	self assert: (self lzw: #[45 45 45 45 45 65 45 45 45 66] earlyChange: 1)
		equals: encoded.
	decoded := self decode: encoded with: '<< /Filter /LZWDecode >>'.
	self assert: decoded bytes equals: #[45 45 45 45 45 65 45 45 45 66].
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> lzwWithPngPredictor [
	<gtExample>
	| data decoded |
	data := self noiseBytes: 96.
	decoded := self
				decode: (self lzw: (self pngUp: data rowLength: 12) earlyChange: 1)
				with: '<< /Filter /LZWDecode /DecodeParms << /Predictor 12 /Columns 12 >> >>'.
	self assert: decoded bytes equals: data.
	^decoded
]

{ #category : 'support' }
GtPdfiFilterExamples >> malformedStreamsBytes [
	"One page whose contents hold a byte that is not a base-85 digit, an image with the unsupported filter /Crypt, and an image whose PNG row has an unknown filter type"
	^self pdfWithObjects: 
			{'<< /Type /Catalog /Pages 2 0 R >>'.
			'<< /Type /Pages /Kids [3 0 R] /Count 1 >>'.
			'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /XObject << /Im1 5 0 R /Im2 6 0 R >> >> /Contents 4 0 R >>'.
			self streamWith: '/Filter /ASCII85Decode'
				data: '87cURD]i,"Ebo80{0~>' asByteArray.
			self
				streamWith: '/Type /XObject /Subtype /Image /Width 1 /Height 1 /ColorSpace /DeviceGray /BitsPerComponent 8 /Filter /Crypt'
				data: #[0].
			self
				streamWith: '/Type /XObject /Subtype /Image /Width 3 /Height 1 /ColorSpace /DeviceGray /BitsPerComponent 8 /Filter /FlateDecode /DecodeParms << /Predictor 12 /Columns 3 >>'
				data: (self deflate: #[7 1 2 3])}
]

{ #category : 'examples' }
GtPdfiFilterExamples >> malformedStreamsScan [
	<gtExample>
	| scan |
	scan := GtPdfiScanner scan: (GtPdfiFile bytes: self malformedStreamsBytes
						name: 'malformed streams').
	self assert: (scan findings collect: [:each | each class]) asArray
		equals: 
			{GtPdfiStreamDecodeFailedFinding.
			GtPdfiUnsupportedFeatureFinding.
			GtPdfiStreamDecodeFailedFinding}.
	self assert: scan findings first subject equals: (scan table resolve: 4).
	self assert: scan findings first description
		equals: 'object 4: ASCII85Decode failed: the byte 7B at offset 15 is not a base-85 digit'.
	self assert: scan findings second subject equals: (scan table resolve: 5).
	self assert: scan findings second description equals: 'filter /Crypt'.
	self assert: scan findings third subject equals: (scan table resolve: 6).
	self assert: scan findings third description
		equals: 'object 6: the PNG row at offset 0 has the unknown filter type 7 and is decoded as None'.
	self assert: (scan table resolve: 6) value decoded bytes equals: #[1 2 3].
	^scan
]

{ #category : 'support' }
GtPdfiFilterExamples >> noiseBytes: aSize [
	"A fixed pseudo-random sequence of 16 byte values: enough repeats for LZW codes of every width, and enough data to fill the table"
	| seed |
	seed := 42.
	^((1 to: aSize) collect: 
			[:each |
			seed := (seed * 1103515245 + 12345) \\ 2147483648.
			(seed bitShift: -16) \\ 16])
		asByteArray
]

{ #category : 'support' }
GtPdfiFilterExamples >> pack: aCollection bits: aBits samplesPerRow: aCount [
	"Samples most significant bit first, every row padded to whole bytes"
	| out |
	out := WriteStream on: ByteArray new.
	1 to: aCollection size
		by: aCount
		do: 
			[:rowStart |
			| buffer count |
			buffer := 0.
			count := 0.
			rowStart to: rowStart + aCount - 1
				do: 
					[:index |
					buffer := (buffer bitShift: aBits) + (aCollection at: index).
					count := count + aBits].
			[count \\ 8 = 0] whileFalse: 
					[buffer := buffer bitShift: 1.
					count := count + 1].
			count // 8 to: 1
				by: -1
				do: [:byteIndex | out nextPut: ((buffer bitShift: (byteIndex - 1) * -8) bitAnd: 255)]].
	^out contents
]

{ #category : 'support' }
GtPdfiFilterExamples >> pageContents [
	^'q 80 0 0 40 20 140 cm /Im1 Do Q q 80 0 0 40 100 140 cm /Im2 Do Q 0 0 1 rg 20 20 160 100 re f'
		asByteArray
]

{ #category : 'examples' }
GtPdfiFilterExamples >> partialLastRows [
	"A last row cut short is decoded as far as it goes, as MuPDF decodes it"
	<gtExample>
	| png tiff |
	png := self decode: (self deflate: #[0 1 2 3 0 9 9 9 1 4 5])
				with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 12 /Columns 3 >> >>'.
	self assert: png bytes equals: #[1 2 3 9 9 9 4 9].
	tiff := self decode: (self deflate: #[1 1 1 5 1])
				with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 2 /Columns 3 >> >>'.
	self assert: tiff bytes equals: #[1 2 3 5 6].
	^
	{png.
	tiff}
]

{ #category : 'support' }
GtPdfiFilterExamples >> pdfWithObjects: aCollection [
	"A PDF 1.4 file whose object n has the nth body, with an xref table of their exact offsets and a trailer whose /Root is object 1"
	| out offsets xref |
	out := WriteStream on: ByteArray new.
	out nextPutAll: ('%PDF-1.4' , String lf) asByteArray.
	offsets := aCollection asArray withIndexCollect: 
					[:body :index |
					| offset |
					offset := out position.
					out
						nextPutAll: (index printString , ' 0 obj' , String lf) asByteArray;
						nextPutAll: body asByteArray;
						nextPutAll: (String lf , 'endobj' , String lf) asByteArray.
					offset].
	xref := out position.
	out
		nextPutAll: ('xref' , String lf , '0 ' , (aCollection size + 1) printString
				, String lf , '0000000000 65535 f '
				, String lf) asByteArray.
	offsets do: 
			[:each |
			out
				nextPutAll: ((each printPaddedWith: $0 to: 10) , ' 00000 n ' , String lf)
						asByteArray].
	out
		nextPutAll: ('trailer' , String lf , '<< /Size '
				, (aCollection size + 1) printString , ' /Root 1 0 R >>'
				, String lf , 'startxref'
				, String lf , xref printString
				, String lf , '%%EOF'
				, String lf) asByteArray.
	^out contents
]

{ #category : 'support' }
GtPdfiFilterExamples >> png: aByteArray rowLength: aRowLength bytesPerPixel: aBytesPerPixel [
	"Every row starts with a PNG filter type, 0 to 4 in turn, and holds its differences to the prediction of that type"
	| out previous |
	out := WriteStream on: ByteArray new.
	previous := ByteArray new: aRowLength.
	1 to: aByteArray size
		by: aRowLength
		do: 
			[:start |
			| row type |
			row := aByteArray copyFrom: start to: start + aRowLength - 1.
			type := (start - 1) // aRowLength \\ 5.
			out nextPut: type.
			row withIndexDo: 
					[:byte :index |
					out
						nextPut: (byte - (self
										pngPrediction: type
										row: row
										previous: previous
										at: index
										bytesPerPixel: aBytesPerPixel))
								\\ 256].
			previous := row].
	^out contents
]

{ #category : 'support' }
GtPdfiFilterExamples >> pngPrediction: aType row: aRow previous: aPreviousRow at: anIndex bytesPerPixel: aBytesPerPixel [
	"The PNG specification, section 9: None, Sub, Up, Average and Paeth"
	| left up upperLeft estimate paeth |
	left := anIndex > aBytesPerPixel
				ifTrue: [aRow at: anIndex - aBytesPerPixel]
				ifFalse: [0].
	up := aPreviousRow at: anIndex.
	upperLeft := anIndex > aBytesPerPixel
				ifTrue: [aPreviousRow at: anIndex - aBytesPerPixel]
				ifFalse: [0].
	estimate := left + up - upperLeft.
	paeth := ((estimate - left) abs <= (estimate - up) abs
				and: [(estimate - left) abs <= (estimate - upperLeft) abs])
					ifTrue: [left]
					ifFalse: 
						[(estimate - up) abs <= (estimate - upperLeft) abs
							ifTrue: [up]
							ifFalse: [upperLeft]].
	^
	{0.
	left.
	up.
	(left + up) // 2.
	paeth} at: aType + 1
]

{ #category : 'examples' }
GtPdfiFilterExamples >> pngPredictorIndependentRows [
	"Rows written by a PNG encoder independent of GtPdfi, with the filter types 0 to 4 in turn: 3 colours of 4 bits are 12 bits per pixel, which make 2 bytes per pixel, as MuPDF, pdf.js and xpdf count them"
	<gtExample>
	| rows samples decoded |
	rows := #[0 0 48 170 110 124 212 118 98 1 152 24 74 222 114 6 154 46 2 24 104 184 8 88 168 248 72 3 240 40 97 211 197 55 169 155 4 24 104 184 190 88 168 122 72 0 248 184 194 22 180 156 206 74].
	samples := #[0 48 170 110 124 212 118 98 152 24 226 246 84 252 238 42 176 128 154 254 172 164 230 114 72 104 210 134 132 204 94 58 96 208 138 142 220 116 86 130 248 184 194 22 180 156 206 74].
	decoded := self decode: (self deflate: rows)
				with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 15 /Colors 3 /BitsPerComponent 4 /Columns 5 >> >>'.
	self assert: decoded bytes equals: samples.
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> pngPredictorRowFilters [
	<gtExample>
	^#(#(3 8 4) #(1 16 3) #(1 2 9) #(3 4 5) #(4 8 2) #(3 2 7)) collect: 
			[:each |
			| colors bits columns rowLength samples decoded |
			colors := each first.
			bits := each second.
			columns := each third.
			rowLength := (colors * bits * columns + 7) // 8.
			samples := (self samples: rowLength * 6 bits: 8) asByteArray.
			decoded := self
						decode: (self deflate: (self
										png: samples
										rowLength: rowLength
										bytesPerPixel: (colors * bits + 7) // 8))
						with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 15 /Colors '
								, colors printString , ' /BitsPerComponent '
								, bits printString , ' /Columns '
								, columns printString , ' >> >>'.
			self assert: decoded bytes equals: samples.
			decoded]
]

{ #category : 'examples' }
GtPdfiFilterExamples >> pngUnknownRowFilterType [
	"MuPDF reads an unknown PNG filter type as None, with a warning"
	<gtExample>
	| decoded |
	decoded := self decode: (self deflate: #[7 1 2 3 0 4 5 6 9 7 8 9])
				with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 12 /Columns 3 >> >>'.
	self assert: decoded bytes equals: #[1 2 3 4 5 6 7 8 9].
	self assert: decoded problems asArray
		equals: #('the PNG row at offset 0 has the unknown filter type 7 and is decoded as None, as is 1 more row').
	^decoded
]

{ #category : 'support' }
GtPdfiFilterExamples >> pngUp: aByteArray rowLength: anInteger [
	"Every row starts with the PNG filter type 2 (Up) and holds its differences to the row above"
	| out previous |
	out := WriteStream on: ByteArray new.
	previous := ByteArray new: anInteger.
	1 to: aByteArray size
		by: anInteger
		do: 
			[:start |
			| row |
			row := aByteArray copyFrom: start to: start + anInteger - 1.
			out nextPut: 2.
			row
				withIndexDo: [:byte :index | out nextPut: (byte - (previous at: index)) \\ 256].
			previous := row].
	^out contents
]

{ #category : 'examples' }
GtPdfiFilterExamples >> predictorRowsLongerThanTheData [
	"A row longer than all the data comes from wrong parameters; it is never allocated, however large it is"
	<gtExample>
	| empty |
	empty := self decode: (self deflate: #[])
				with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 12 /Columns 2305843009213693952 >> >>'.
	self assert: empty bytes equals: #[].
	^(
	{'/Predictor 12 /Columns 1000000'
		-> 'the PNG predictor (1000000 columns, 1 colors, 8 bits) has rows of 1000001 bytes, more than the 4 bytes of data'.
	'/Predictor 12 /Colors 1000000'
		-> 'the PNG predictor (1 columns, 1000000 colors, 8 bits) has rows of 1000001 bytes, more than the 4 bytes of data'.
	'/Predictor 2 /Columns 1000000'
		-> 'the TIFF predictor (1000000 columns, 1 colors, 8 bits) has rows of 1000000 bytes, more than the 4 bytes of data'.
	'/Predictor 12 /Columns 2305843009213693952'
		-> 'the PNG predictor (2305843009213693952 columns, 1 colors, 8 bits) has rows of 2305843009213693953 bytes, more than the 4 bytes of data'}
			collect: 
				[:each |
				| decoded |
				decoded := self decode: (self deflate: #[0 1 2 3])
							with: '<< /Filter /FlateDecode /DecodeParms << ' , each key , ' >> >>'.
				self assert: decoded isDecoded not.
				self assert: decoded reason equals: each value.
				decoded])
			copyWith: empty
]

{ #category : 'support' }
GtPdfiFilterExamples >> runLength: aByteArray [
	"Three or more equal bytes as a repeat run, other bytes as literal runs of at most 128 bytes, then the end byte 128"
	| out literal index |
	out := WriteStream on: ByteArray new.
	literal := OrderedCollection new.
	index := 1.
	[index <= aByteArray size] whileTrue: 
			[| byte count |
			byte := aByteArray at: index.
			count := 1.
			
			[index + count <= aByteArray size
				and: [(aByteArray at: index + count) = byte and: [count < 128]]]
					whileTrue: [count := count + 1].
			count >= 3
				ifTrue: 
					[self flushLiteral: literal on: out.
					out
						nextPut: 257 - count;
						nextPut: byte.
					index := index + count]
				ifFalse: 
					[literal addLast: byte.
					literal size = 128 ifTrue: [self flushLiteral: literal on: out].
					index := index + 1]].
	self flushLiteral: literal on: out.
	out nextPut: 128.
	^out contents
]

{ #category : 'examples' }
GtPdfiFilterExamples >> runLengthMalformed [
	<gtExample>
	| cases |
	cases :=
			{#[1 7 7 5 1 2]
				-> 'the run of 6 bytes at offset 3 goes past the end of the data'.
			#[200] -> 'the repeated run at offset 0 has no byte to repeat'}.
	^cases collect: 
			[:each |
			| decoded |
			decoded := self decode: each key with: '<< /Filter /RunLengthDecode >>'.
			self assert: decoded reason equals: 'RunLengthDecode failed: ' , each value.
			decoded]
]

{ #category : 'examples' }
GtPdfiFilterExamples >> runLengthRuns [
	<gtExample>
	| decoded |
	decoded := self decode: #[2 1 2 3 254 7 128 9]
				with: '<< /Filter /RunLengthDecode >>'.
	self assert: decoded bytes equals: #[1 2 3 7 7 7].
	^decoded
]

{ #category : 'examples' }
GtPdfiFilterExamples >> runLengthSampleBytes [
	<gtExample>
	| data decoded |
	data := self sampleBytes , (ByteArray new: 300 withAll: 5).
	decoded := self decode: (self runLength: data)
				with: '<< /Filter /RunLengthDecode >>'.
	self assert: decoded bytes equals: data.
	^decoded
]

{ #category : 'support' }
GtPdfiFilterExamples >> sampleBytes [
	"Every byte value, a run of zeros and some text: every encoder meets every byte, a group of zeros and repeats"
	^(0 to: 255) asByteArray , (ByteArray new: 9) , self helloWorld
]

{ #category : 'support' }
GtPdfiFilterExamples >> samples: aCount bits: aBits [
	"A fixed sequence of samples that uses the whole range of the bit depth"
	| modulus |
	modulus := 1 bitShift: aBits.
	^(1 to: aCount)
		collect: [:index | (index * index * 37 + (index * 11)) \\ modulus]
]

{ #category : 'support' }
GtPdfiFilterExamples >> stream: aDictionaryString raw: aByteArray decoded: aDecodeOutcome [
	^GtPdfiStream
		dictionary: (self dictionary: aDictionaryString)
		raw: aByteArray
		rawRange: GtPdfiNoRange new
		decoded: aDecodeOutcome
		range: GtPdfiNoRange new
]

{ #category : 'support' }
GtPdfiFilterExamples >> streamWith: aDictionaryString data: aByteArray [
	^('<< ' , aDictionaryString , ' /Length ' , aByteArray size printString
		, ' >>' , String lf
		, 'stream' , String lf)
		asByteArray , aByteArray
		, (String lf , 'endstream') asByteArray
]

{ #category : 'support' }
GtPdfiFilterExamples >> tiffDifferences: aCollection colors: aColors bits: aBits samplesPerRow: aCount [
	"TIFF predictor 2: every sample after the first pixel of a row as its difference to the same component of the pixel on its left"
	^(1 to: aCollection size) collect: 
			[:index |
			(index - 1) \\ aCount < aColors
				ifTrue: [aCollection at: index]
				ifFalse: 
					[((aCollection at: index) - (aCollection at: index - aColors))
						\\ (1 bitShift: aBits)]]
]

{ #category : 'examples' }
GtPdfiFilterExamples >> tiffPredictorBitDepths [
	<gtExample>
	^#(#(8 3 4) #(4 1 5) #(16 2 3) #(1 1 10) #(2 3 5)) collect: 
			[:each |
			| bits colors columns samples differences decoded |
			bits := each first.
			colors := each second.
			columns := each third.
			samples := self samples: 2 * colors * columns bits: bits.
			differences := self
						tiffDifferences: samples
						colors: colors
						bits: bits
						samplesPerRow: colors * columns.
			decoded := self
						decode: (self deflate: (self
										pack: differences
										bits: bits
										samplesPerRow: colors * columns))
						with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 2 /Colors '
								, colors printString , ' /BitsPerComponent '
								, bits printString , ' /Columns '
								, columns printString , ' >> >>'.
			self assert: decoded bytes
				equals: (self
						pack: samples
						bits: bits
						samplesPerRow: colors * columns).
			decoded]
]

{ #category : 'examples' }
GtPdfiFilterExamples >> unsupportedEncodings [
	<gtExample>
	| crypt predictor |
	crypt := self decode: #[1 2 3 4] with: '<< /Filter [/Crypt] >>'.
	self assert: crypt feature equals: 'filter /Crypt'.
	predictor := self decode: (self deflate: #[1 2 3 4])
				with: '<< /Filter /FlateDecode /DecodeParms << /Predictor 5 >> >>'.
	self assert: predictor feature equals: 'predictor 5'.
	^
	{crypt.
	predictor}
]
