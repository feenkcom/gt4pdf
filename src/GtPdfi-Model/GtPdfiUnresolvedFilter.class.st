"
I am the filter chain of a stream whose /Filter or /DecodeParms, or one of their items, is a reference that names no object (PDF 32000-1 §7.3.10). Decoding with me answers a GtPdfiDecodeFailedStream with that reason, so the scan reports it as a finding.
"
Class {
	#name : 'GtPdfiUnresolvedFilter',
	#superclass : 'GtPdfiStreamFilter',
	#instVars : [
		'reason'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiUnresolvedFilter class >> reason: aString [
	^self new setReason: aString
]

{ #category : 'decoding' }
GtPdfiUnresolvedFilter >> decode: aByteArray name: aString [
	^GtPdfiDecodeFailedStream reason: reason
]

{ #category : 'printing' }
GtPdfiUnresolvedFilter >> printOn: aStream [
	aStream nextPutAll: reason
]

{ #category : 'initialization' }
GtPdfiUnresolvedFilter >> setReason: aString [
	reason := aString
]
