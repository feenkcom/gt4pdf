"
I am the /FlateDecode filter: I check the zlib header (RFC 1950), inflate the data with the image's ZLibReadStream, then undo my predictor. A failure names the problem: no zlib header, another compression method, a preset dictionary, data that end too early, a missing or wrong checksum.
"
Class {
	#name : 'GtPdfiFlateFilter',
	#superclass : 'GtPdfiPredictedFilter',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiFlateFilter class >> filterName [
	^'FlateDecode'
]

{ #category : 'decoding' }
GtPdfiFlateFilter >> checkZlibHeaderOf: aByteArray [
	"RFC 1950 §2.2: CMF and FLG together are a multiple of 31, the compression method is 8 and no preset dictionary is used"
	| method |
	aByteArray size < 2
		ifTrue: [^self fail: 'the data are too short for a zlib header'].
	(aByteArray first * 256 + aByteArray second) \\ 31 = 0
		ifFalse: [^self fail: 'the first two bytes are not a zlib header'].
	method := aByteArray first bitAnd: 15.
	method = 8
		ifFalse: 
			[^self
				fail: 'the zlib header names the compression method ' , method printString
						, ', not 8 (deflate)'].
	(aByteArray second bitAnd: 32) = 0
		ifFalse: [^self fail: 'the zlib header asks for a preset dictionary']
]

{ #category : 'decoding' }
GtPdfiFlateFilter >> decodeBytes: aByteArray [
	"ZLibReadStream reads past the end of truncated data, and signals the resumable CRCError for a missing or wrong Adler-32 checksum, which is a decode failure too"
	| reason |
	self checkZlibHeaderOf: aByteArray.
	reason := 
			[
			[[^(ZLibReadStream on: aByteArray) upToEnd asByteArray]
				on: SubscriptOutOfBounds
				do: [:error | 'the compressed data end too early']]
					on: CRCError
					do: [:error | 'the Adler-32 checksum at the end is missing or wrong']]
					on: Error
					do: [:error | 'the compressed data are invalid'].
	^self fail: reason
]
