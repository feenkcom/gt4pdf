"
I compress content streams and write every dictionary on one line.
"
Class {
	#name : 'GtPdfwCompactMode',
	#superclass : 'GtPdfwWriteMode',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwCompactMode >> commentLineOf: aDescription index: anInteger [
	^ByteArray new
]

{ #category : 'writing' }
GtPdfwCompactMode >> contentEncoding [
	^GtPdfwFlateEncoding new
]

{ #category : 'accessing' }
GtPdfwCompactMode >> description [
	^'compact'
]

{ #category : 'writing' }
GtPdfwCompactMode >> writeDictionary: aDictionary on: aByteSink [
	aDictionary writeOnOneLineOn: aByteSink
]
