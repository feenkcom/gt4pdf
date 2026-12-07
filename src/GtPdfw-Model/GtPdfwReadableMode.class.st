"
I write content streams uncompressed and dictionaries of more than four entries one entry per line, so that a written PDF can be read as text.
"
Class {
	#name : 'GtPdfwReadableMode',
	#superclass : 'GtPdfwWriteMode',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwReadableMode >> commentLineFor: aCommand index: anInteger [
	"WRITER.md §W6.4: every content command first writes %, its index and its description"
	^('% ' , anInteger printString , ' ' , aCommand description) asByteArray
		, #[10]
]

{ #category : 'writing' }
GtPdfwReadableMode >> contentEncoding [
	^GtPdfwPlainEncoding new
]

{ #category : 'accessing' }
GtPdfwReadableMode >> description [
	^'readable'
]

{ #category : 'writing' }
GtPdfwReadableMode >> writeDictionary: aDictionary on: aByteSink [
	"WRITER.md §W4.2 rule 7: more than 4 entries go on their own lines"
	aDictionary size > 4
		ifTrue: [aDictionary writeOnLinesOn: aByteSink]
		ifFalse: [aDictionary writeOnOneLineOn: aByteSink]
]
