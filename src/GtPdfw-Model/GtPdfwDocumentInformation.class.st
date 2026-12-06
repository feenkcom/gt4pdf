"
I am the information of a document (title, author, subject, keywords, creation date), a value written as the /Info dictionary.
"
Class {
	#name : 'GtPdfwDocumentInformation',
	#superclass : 'Object',
	#instVars : [
		'entries'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwDocumentInformation class >> keyOrder [
	"WRITER.md §W5.9: Title, Author, Subject, Keywords, CreationDate, then /Producer"
	^#('Title' 'Author' 'Subject' 'Keywords' 'CreationDate')
]

{ #category : 'converting' }
GtPdfwDocumentInformation class >> pdfDateOf: aDateAndTime [
	"WRITER.md §W5.9: D:YYYYMMDDHHmmSS, then Z for UTC or the offset as +HH'mm"
	| offset |
	offset := aDateAndTime offset.
	^String streamContents: 
			[:aStream |
			aStream nextPutAll: 'D:'.
			
			{aDateAndTime year -> 4.
			aDateAndTime month -> 2.
			aDateAndTime dayOfMonth -> 2.
			aDateAndTime hour -> 2.
			aDateAndTime minute -> 2.
			aDateAndTime second -> 2}
					do: [:each | aStream nextPutAll: (each key printPaddedWith: $0 to: each value)].
			offset isZero
				ifTrue: [aStream nextPut: $Z]
				ifFalse: 
					[aStream
						nextPut: (offset negative ifTrue: [$-] ifFalse: [$+]);
						nextPutAll: (offset abs hours printPaddedWith: $0 to: 2);
						nextPut: $';
						nextPutAll: (offset abs minutes printPaddedWith: $0 to: 2)]]
]

{ #category : 'instance creation' }
GtPdfwDocumentInformation class >> title: aString [
	^self new withTitle: aString
]

{ #category : 'printing' }
GtPdfwDocumentInformation >> description [
	"WRITER.md §W6.2: the quoted title, then the other given entries by name"
	^String streamContents: 
			[:aStream |
			aStream nextPutAll: 'information'.
			self entries do: 
					[:each |
					each key = 'Title'
						ifFalse: 
							[aStream
								space;
								nextPutAll: each key asLowercase].
					aStream
						space;
						nextPutAll: (GtPdfwDescriptionText quoted: each value)]]
]

{ #category : 'writing' }
GtPdfwDocumentInformation >> dictionary [
	"WRITER.md §W5.9: the given entries as text strings, then always /Producer (GtPdfw)"
	| dictionary |
	dictionary := GtPdfwDictionary new.
	self entries do: 
			[:each |
			dictionary at: each key put: (GtPdfwLiteralString textString: each value)].
	dictionary at: 'Producer' put: (GtPdfwLiteralString textString: 'GtPdfw').
	^dictionary
]

{ #category : 'accessing' }
GtPdfwDocumentInformation >> entries [
	"The given entries in the order of WRITER.md §W5.9"
	^(self class keyOrder select: [:each | entries includesKey: each])
		collect: [:each | each -> (entries at: each)]
]

{ #category : 'commands' }
GtPdfwDocumentInformation >> flowCommands [
	^{GtPdfwInformationCommand information: self}
]

{ #category : 'views' }
GtPdfwDocumentInformation >> gtEntriesFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Entries';
		question: 'Which entries does the information dictionary of the document hold?';
		priority: 10;
		items: [self entries , {'Producer' -> 'GtPdfw'}];
		column: 'Key'
			text: [:each | each key]
			width: 120;
		column: 'Value' text: [:each | each value]
]

{ #category : 'initialization' }
GtPdfwDocumentInformation >> initialize [
	super initialize.
	entries := Dictionary new
]

{ #category : 'printing' }
GtPdfwDocumentInformation >> printOn: aStream [
	aStream nextPutAll: self description
]

{ #category : 'initialization' }
GtPdfwDocumentInformation >> setEntries: aDictionary [
	entries := aDictionary
]

{ #category : 'accessing' }
GtPdfwDocumentInformation >> title [
	^entries at: 'Title' ifAbsent: ['']
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> with: aKey value: aString [
	"I am a value: every change answers a new information"
	^self class new setEntries: ((entries copy)
				at: aKey put: aString;
				yourself)
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withAuthor: aString [
	^self with: 'Author' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withCreationDate: aDateAndTime [
	^self with: 'CreationDate' value: (self class pdfDateOf: aDateAndTime)
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withKeywords: aString [
	^self with: 'Keywords' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withSubject: aString [
	^self with: 'Subject' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withTitle: aString [
	^self with: 'Title' value: aString
]

{ #category : 'writing' }
GtPdfwDocumentInformation >> writeOn: aFileWriter [
	"WRITER.md §W4.5 item 6: the information dictionary is reserved and written at finish; the trailer names it"
	| reference |
	reference := aFileWriter reserve.
	aFileWriter
		write: self dictionary
		as: reference
		kind: 'Info'.
	^reference
]
