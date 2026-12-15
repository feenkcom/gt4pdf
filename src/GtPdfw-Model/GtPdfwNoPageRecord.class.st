"
I am the page record when no page has begun or the page is not recorded.
"
Class {
	#name : 'GtPdfwNoPageRecord',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'recording' }
GtPdfwNoPageRecord >> add: aCommandRecord bytes: aByteArray [
	
]

{ #category : 'accessing' }
GtPdfwNoPageRecord >> bytesIn: anInterval [
	^ByteArray new
]

{ #category : 'accessing' }
GtPdfwNoPageRecord >> commandRecords [
	^#()
]

{ #category : 'accessing' }
GtPdfwNoPageRecord >> content [
	^ByteArray new
]

{ #category : 'accessing' }
GtPdfwNoPageRecord >> formRecords [
	^#()
]

{ #category : 'printing' }
GtPdfwNoPageRecord >> highlightedTextOf: anInterval [
	^'No recorded page: no page has begun, or the page is not recorded.'
		asRopedText
]

{ #category : 'printing' }
GtPdfwNoPageRecord >> highlightedTextOfLastCommand [
	^self highlightedTextOf: (1 to: 0)
]

{ #category : 'current page' }
GtPdfwNoPageRecord >> pageExecutionClosingGroups: anInteger [
	^GtPdfwNoPageExecution
		reason: 'No recorded page: no page has begun yet, or the current page is not recorded.'
]

{ #category : 'previewing' }
GtPdfwNoPageRecord >> preview [
	^GtPdfwNoPagePreview
		reason: 'No recorded page: no page has begun, or the page is not recorded.'
]

{ #category : 'previewing' }
GtPdfwNoPageRecord >> previewHighlighting: aCommand [
	^self preview
]

{ #category : 'previewing' }
GtPdfwNoPageRecord >> previewUpTo: aCommandRecord [
	^self preview
]

{ #category : 'printing' }
GtPdfwNoPageRecord >> printOn: aStream [
	aStream nextPutAll: 'no page record'
]
