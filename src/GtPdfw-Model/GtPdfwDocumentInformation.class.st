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

{ #category : 'xmp' }
GtPdfwDocumentInformation class >> isXmlCharacter: aCharacter [
	| code |
	code := aCharacter asInteger.
	^(#(9 10 13) includes: code) or: 
			[(code between: 16r20 and: 16rD7FF) or: 
					[(code between: 16rE000 and: 16rFFFD)
						or: [code between: 16r10000 and: 16r10FFFF]]]
]

{ #category : 'accessing' }
GtPdfwDocumentInformation class >> keyOrder [
	"WRITER.md §W5.9: Title, Author, Subject, Keywords, CreationDate, then Producer"
	^#('Title' 'Author' 'Subject' 'Keywords' 'CreationDate' 'Producer')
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

{ #category : 'xmp' }
GtPdfwDocumentInformation class >> xmlTextOf: aString [
	"XML 1.0 §2.2, §2.4 and §2.11: & and < and > escaped, CR as a character reference so that end-of-line handling keeps it; a character outside the Char production cannot be written, so the metadata could not repeat the entry"
	| escapes |
	escapes := Dictionary newFrom: 
					{$& -> '&amp;'.
					$< -> '&lt;'.
					$> -> '&gt;'.
					Character cr -> '&#xD;'}.
	^String streamContents: 
			[:aStream |
			aString do: 
					[:each |
					(self isXmlCharacter: each)
						ifFalse: 
							[GtPdfwWriterError
								signal: 'An information text has the character '
										, (GtPdfwDescriptionText codePoint: each asInteger)
											, ', which XMP metadata cannot hold'].
					aStream nextPutAll: (escapes at: each ifAbsent: [String with: each])]]
]

{ #category : 'xmp' }
GtPdfwDocumentInformation class >> xmpDateOf: aPdfDateString [
	"The date of pdfDateOf: as XMP writes it: D:YYYYMMDDHHmmSS+HH'mm becomes YYYY-MM-DDTHH:mm:SS+HH:mm, and Z stays Z"
	| digits |
	digits := aPdfDateString allButFirst: 2.
	^String streamContents: 
			[:aStream |
			aStream
				nextPutAll: (digits copyFrom: 1 to: 4);
				nextPut: $-;
				nextPutAll: (digits copyFrom: 5 to: 6);
				nextPut: $-;
				nextPutAll: (digits copyFrom: 7 to: 8);
				nextPut: $T;
				nextPutAll: (digits copyFrom: 9 to: 10);
				nextPut: $:;
				nextPutAll: (digits copyFrom: 11 to: 12);
				nextPut: $:;
				nextPutAll: (digits copyFrom: 13 to: 14).
			digits size = 15
				ifTrue: [aStream nextPut: $Z]
				ifFalse: 
					[aStream
						nextPutAll: (digits copyFrom: 15 to: 17);
						nextPut: $:;
						nextPutAll: (digits copyFrom: 19 to: 20)]]
]

{ #category : 'xmp' }
GtPdfwDocumentInformation class >> xmpPropertyOf: aKey [
	"ISO 19005-2 §6.6.2.3.1, Table 3: the XMP property of an information entry, with the text around its value"
	^(Dictionary newFrom: 
			{'Title'
				-> #('dc:title' '<rdf:Alt><rdf:li xml:lang="x-default">' '</rdf:li></rdf:Alt>').
			'Author' -> #('dc:creator' '<rdf:Seq><rdf:li>' '</rdf:li></rdf:Seq>').
			'Subject'
				-> #('dc:description' '<rdf:Alt><rdf:li xml:lang="x-default">' '</rdf:li></rdf:Alt>').
			'Keywords' -> #('pdf:Keywords' '' '').
			'CreationDate' -> #('xmp:CreateDate' '' '').
			'Producer' -> #('pdf:Producer' '' '')})
		at: aKey
]

{ #category : 'printing' }
GtPdfwDocumentInformation >> description [
	"WRITER.md §W6.2: the quoted title, then the other given entries by name; the producer is not described"
	^String streamContents: 
			[:aStream |
			aStream nextPutAll: 'information'.
			(self entries reject: [:each | each key = 'Producer']) do: 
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
	"WRITER.md §W5.9: the entries as text strings, /Producer (GtPdfw) unless changed or removed"
	| dictionary |
	dictionary := GtPdfwDictionary new.
	self entries do: 
			[:each |
			dictionary at: each key put: (GtPdfwLiteralString textString: each value)].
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
		items: [self entries];
		column: 'Key'
			text: [:each | each key]
			width: 120;
		column: 'Value' text: [:each | each value]
]

{ #category : 'initialization' }
GtPdfwDocumentInformation >> initialize [
	super initialize.
	entries := Dictionary new.
	entries at: 'Producer' put: 'GtPdfw'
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
GtPdfwDocumentInformation >> withAuthor: aString [
	^self withEntry: 'Author' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withCreationDate: aDateAndTime [
	^self withEntry: 'CreationDate' value: (self class pdfDateOf: aDateAndTime)
]

{ #category : 'private' }
GtPdfwDocumentInformation >> withEntry: aKey value: aString [
	"I am a value: every change answers a new information"
	^self class new setEntries: ((entries copy)
				at: aKey put: aString;
				yourself)
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withKeywords: aString [
	^self withEntry: 'Keywords' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withProducer: aString [
	^self withEntry: 'Producer' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withSubject: aString [
	^self withEntry: 'Subject' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withTitle: aString [
	^self withEntry: 'Title' value: aString
]

{ #category : 'copying' }
GtPdfwDocumentInformation >> withoutProducer [
	^self class new setEntries: ((entries copy)
				removeKey: 'Producer' ifAbsent: [];
				yourself)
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

{ #category : 'writing' }
GtPdfwDocumentInformation >> writeXmpPropertiesOn: aStream [
	"ISO 19005-2 §6.6.2.3.1: each entry as its XMP property, with the same value"
	self entries do: 
			[:each |
			| property |
			property := self class xmpPropertyOf: each key.
			aStream
				lf;
				nextPut: $<;
				nextPutAll: property first;
				nextPut: $>;
				nextPutAll: property second;
				nextPutAll: (self class xmlTextOf: (each key = 'CreationDate'
									ifTrue: [self class xmpDateOf: each value]
									ifFalse: [each value]));
				nextPutAll: property third;
				nextPutAll: '</';
				nextPutAll: property first;
				nextPut: $>]
]
