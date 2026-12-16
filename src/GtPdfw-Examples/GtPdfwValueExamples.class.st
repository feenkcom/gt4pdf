"
I show how PDF values, streams and indirect objects are serialized, with the facts of the specification.
"
Class {
	#name : 'GtPdfwValueExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'examples' }
GtPdfwValueExamples >> arrays [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwArray new.
			'[]'}.

			{GtPdfwArray withAll: 
					{GtPdfwInteger value: 1.
					GtPdfwReal value: 0.5.
					GtPdfwName named: 'A'.
					GtPdfwLiteralString bytes: 'x' asByteArray.
					GtPdfwReference number: 3}.
			'[1 0.5 /A (x) 3 0 R]'}.

			{GtPdfwArray withAll: 
					{GtPdfwArray withAll: {GtPdfwInteger value: 1}.
					GtPdfwArray new}.
			'[[1] []]'}}
]

{ #category : 'support' }
GtPdfwValueExamples >> assertValues: aCollectionOfPairs [
	aCollectionOfPairs
		do: [:each | self assert: each first pdfBytes asString equals: each second].
	^aCollectionOfPairs collect: [:each | each first]
]

{ #category : 'examples' }
GtPdfwValueExamples >> compactDictionary [
	<gtExample>
	| dictionary |
	dictionary := self fiveEntryDictionary.
	self assert: (dictionary pdfBytesIn: GtPdfwCompactMode new) asString
		equals: '<< /A 1 /B 2 /C 3 /D 4 /E << /X 1 /Y [1 2] >> >>'.
	^dictionary
]

{ #category : 'examples' }
GtPdfwValueExamples >> contentStreams [
	<gtExample>
	| content compressed empty |
	content := GtPdfwStream
				dictionary: GtPdfwDictionary new
				data: self sampleData
				encoding: GtPdfwContentRequest new.
	compressed := GtPdfwCompactMode new flateEncoding encode: self sampleData.
	self assert: (self dictionaryLineOf: content in: GtPdfwCompactMode new)
		equals: '<< /Length ' , compressed size printString
				, ' /Filter /FlateDecode >>'.
	self assert: (self dictionaryLineOf: content in: GtPdfwReadableMode new)
		equals: '<< /Length 200 >>'.
	empty := GtPdfwStream
				dictionary: GtPdfwDictionary new
				data: #[]
				encoding: GtPdfwContentRequest new.
	self assert: (empty pdfBytesIn: GtPdfwCompactMode new) asString
		equals: (String lf join: #('<< /Length 0 >>' 'stream' '' 'endstream')).
	^content
]

{ #category : 'examples' }
GtPdfwValueExamples >> destinationNamesAndUris [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwLiteralString destinationName: 'start'.
			'(start)'}.

			{GtPdfwLiteralString destinationName: 'Grüße'.
			'(Gr\303\274\303\237e)'}.

			{GtPdfwLiteralString destinationName: 'a (b)'.
			'(a \(b\))'}.

			{GtPdfwLiteralString uri: 'https://gtoolkit.com'.
			'(https://gtoolkit.com)'}.

			{GtPdfwLiteralString uri: 'https://gtoolkit.com/a b/Grüße?x=1%'.
			'(https://gtoolkit.com/a%20b/Gr%C3%BC%C3%9Fe?x=1%)'}}
]

{ #category : 'examples' }
GtPdfwValueExamples >> dictionaries [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwDictionary new.
			'<< >>'}.

			{(GtPdfwDictionary new)
				at: 'Type' put: (GtPdfwName named: 'Page');
				at: 'Count' put: (GtPdfwInteger value: 1);
				yourself.
			'<< /Type /Page /Count 1 >>'}.

			{self replacedKeyDictionary.
			'<< /A 3 /B 2 >>'}}
]

{ #category : 'support' }
GtPdfwValueExamples >> dictionaryLineOf: aStream in: aWriteMode [
	| bytes |
	bytes := aStream pdfBytesIn: aWriteMode.
	^(bytes first: (bytes indexOf: 10) - 1) asString
]

{ #category : 'examples' }
GtPdfwValueExamples >> emptyName [
	<gtExample>
	^self writerErrorOf: [GtPdfwName named: '']
		equals: 'A name cannot be empty'
]

{ #category : 'support' }
GtPdfwValueExamples >> fiveEntryDictionary [
	^(GtPdfwDictionary new)
		at: 'A' put: (GtPdfwInteger value: 1);
		at: 'B' put: (GtPdfwInteger value: 2);
		at: 'C' put: (GtPdfwInteger value: 3);
		at: 'D' put: (GtPdfwInteger value: 4);
		at: 'E'
			put: ((GtPdfwDictionary new)
					at: 'X' put: (GtPdfwInteger value: 1);
					at: 'Y'
						put: (GtPdfwArray withAll: 
									{GtPdfwInteger value: 1.
									GtPdfwInteger value: 2});
					yourself);
		yourself
]

{ #category : 'examples' }
GtPdfwValueExamples >> fontFileStream [
	<gtExample>
	| stream compressed |
	stream := GtPdfwStream
				dictionary: ((GtPdfwDictionary new)
						at: 'Length1' put: (GtPdfwInteger value: 1234);
						yourself)
				data: self sampleData
				encoding: GtPdfwFlateRequest new.
	compressed := GtPdfwCompactMode new flateEncoding encode: self sampleData.
	self assert: (compressed first: 2) equals: #[16r78 16r5E].
	self assert: (ZLibReadStream on: compressed) upToEnd
		equals: self sampleData.
	
	{GtPdfwReadableMode new.
	GtPdfwCompactMode new} do: 
				[:each |
				self assert: (self dictionaryLineOf: stream in: each)
					equals: '<< /Length1 1234 /Length ' , compressed size printString
							, ' /Filter /FlateDecode >>'].
	^stream
]

{ #category : 'examples' }
GtPdfwValueExamples >> hexStrings [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwHexString bytes: #[0 1 254 255].
			'<0001FEFF>'}.

			{GtPdfwHexString bytes: #[].
			'<>'}.

			{GtPdfwHexString bytes: #[171 205].
			'<ABCD>'}}
]

{ #category : 'examples' }
GtPdfwValueExamples >> indirectObjectAndStream [
	<gtExample>
	| integerObject streamObject bytes |
	integerObject := GtPdfwIndirectObject
				reference: (GtPdfwReference number: 7)
				value: (GtPdfwInteger value: 42).
	streamObject := GtPdfwIndirectObject
				reference: (GtPdfwReference number: 8)
				value: (GtPdfwStream
						dictionary: GtPdfwDictionary new
						data: 'abc' asByteArray
						encoding: GtPdfwPlainEncoding new).
	bytes := integerObject pdfBytes , streamObject pdfBytes.
	self assert: bytes asString
		equals: (String lf
				join: #('7 0 obj' '42' 'endobj' '8 0 obj' '<< /Length 3 >>' 'stream' 'abc' 'endstream' 'endobj' '')).
	self assert: bytes size equals: 70.
	self assert: (GtPdfwWrittenFile md5Of: bytes)
		equals: 'FD20CD3D7294314B125664F772C46A27'.
	^streamObject
]

{ #category : 'examples' }
GtPdfwValueExamples >> integers [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwInteger value: 0.
			'0'}.

			{GtPdfwInteger value: 42.
			'42'}.

			{GtPdfwInteger value: -17.
			'-17'}}
]

{ #category : 'examples' }
GtPdfwValueExamples >> jpegStream [
	"WRITER.md §W4.2 rule 10: the DCT data is written as it is, between stream and endstream"
	<gtExample>
	| data stream dictionaryLine |
	data := ByteArray new: 10 withAll: 7.
	stream := GtPdfwStream
				dictionary: ((GtPdfwDictionary new)
						at: 'Type' put: (GtPdfwName named: 'XObject');
						at: 'Subtype' put: (GtPdfwName named: 'Image');
						at: 'Width' put: (GtPdfwInteger value: 1);
						at: 'Height' put: (GtPdfwInteger value: 1);
						at: 'ColorSpace' put: (GtPdfwName named: 'DeviceRGB');
						at: 'BitsPerComponent' put: (GtPdfwInteger value: 8);
						yourself)
				data: data
				encoding: GtPdfwDctEncoding new.
	dictionaryLine := self dictionaryLineOf: stream in: GtPdfwCompactMode new.
	self assert: dictionaryLine
		equals: '<< /Type /XObject /Subtype /Image /Width 1 /Height 1 /ColorSpace /DeviceRGB /BitsPerComponent 8 /Length 10 /Filter /DCTDecode >>'.
	self assert: ((stream pdfBytesIn: GtPdfwCompactMode new)
				allButFirst: dictionaryLine size + 1)
		equals: ('stream' , String lf) asByteArray , data
				, (String lf , 'endstream') asByteArray.
	^stream
]

{ #category : 'examples' }
GtPdfwValueExamples >> literalStrings [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwLiteralString bytes: 'Hello' asByteArray.
			'(Hello)'}.

			{GtPdfwLiteralString bytes: 'a(b)c\d' asByteArray.
			'(a\(b\)c\\d)'}.

			{GtPdfwLiteralString
				bytes: (String with: Character cr with: Character tab) asByteArray.
			'(\015\011)'}.

			{GtPdfwLiteralString bytes: #[0 127 128 255].
			'(\000\177\200\377)'}}
]

{ #category : 'examples' }
GtPdfwValueExamples >> names [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwName named: 'A B'.
			'/A#20B'}.

			{GtPdfwName named: 'Type'.
			'/Type'}.

			{GtPdfwName named: 'F1'.
			'/F1'}.

			{GtPdfwName named: 'a#b'.
			'/a#23b'}.

			{GtPdfwName named: 'x(y)'.
			'/x#28y#29'}.

			{GtPdfwName named: 'Ä'.
			'/#C3#84'}.

			{GtPdfwName named: 'é/%'.
			'/#C3#A9#2F#25'}.

			{GtPdfwName named: 'Dash-Name_1.2'.
			'/Dash-Name_1.2'}}
]

{ #category : 'examples' }
GtPdfwValueExamples >> readableDictionary [
	"WRITER.md §W4.2 rule 7: five entries go one per line in readable mode, four stay on one line"
	<gtExample>
	| dictionary bytes fourEntries |
	dictionary := self fiveEntryDictionary.
	bytes := dictionary pdfBytesIn: GtPdfwReadableMode new.
	self assert: bytes asString
		equals: (String lf
				join: #('<<' '/A 1' '/B 2' '/C 3' '/D 4' '/E << /X 1 /Y [1 2] >>' '>>')).
	self assert: bytes size equals: 48.
	self assert: (GtPdfwWrittenFile md5Of: bytes)
		equals: 'F6210E6BA71F6989F386B664B637AA4A'.
	fourEntries := GtPdfwDictionary new.
	#('A' 'B' 'C' 'D')
		doWithIndex: [:each :index | fourEntries at: each put: (GtPdfwInteger value: index)].
	self assert: (fourEntries pdfBytesIn: GtPdfwReadableMode new) asString
		equals: '<< /A 1 /B 2 /C 3 /D 4 >>'.
	^dictionary
]

{ #category : 'examples' }
GtPdfwValueExamples >> reals [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwReal value: 0.5.
			'0.5'}.

			{GtPdfwReal value: 1 / 3.
			'0.3333'}.

			{GtPdfwReal value: 2 / 3.
			'0.6667'}.

			{GtPdfwReal value: 0.05.
			'0.05'}.

			{GtPdfwReal value: -0.5.
			'-0.5'}.

			{GtPdfwReal value: -0.00004.
			'0'}.

			{GtPdfwReal value: -0.00005.
			'-0.0001'}.

			{GtPdfwReal value: 12.0.
			'12'}.

			{GtPdfwReal value: -1.25.
			'-1.25'}.

			{GtPdfwReal value: 0.
			'0'}.

			{GtPdfwReal value: 0.00005.
			'0.0001'}.

			{GtPdfwReal value: 0.00015.
			'0.0001'}.

			{GtPdfwReal value: 1.99995.
			'1.9999'}.

			{GtPdfwReal value: 595.2756.
			'595.2756'}.

			{GtPdfwReal value: 841.8898.
			'841.8898'}.

			{GtPdfwReal value: 100.
			'100'}.

			{GtPdfwReal value: (1 / 7) negated.
			'-0.1429'}.

			{GtPdfwReal value: (Color gray: 0.4) red.
			'0.3998'}.

			{GtPdfwReal value: 30 degreesToRadians cos.
			'0.866'}.

			{GtPdfwReal value: 30 degreesToRadians sin.
			'0.5'}}
]

{ #category : 'examples' }
GtPdfwValueExamples >> realsMustBeFinite [
	<gtExample>
	^
	{self writerErrorOf: [GtPdfwReal value: Float nan]
		equals: 'A real must be finite, not Float nan'.
	self writerErrorOf: [GtPdfwReal value: Float infinity]
		equals: 'A real must be finite, not Float infinity'}
]

{ #category : 'examples' }
GtPdfwValueExamples >> realsTakeTheExactRule [
	"WRITER.md §W4.2 rule 2: the direct computation gives the ten-thousandths of the exact value, also next to ties and for large or exact numbers"
	<gtExample>
	| random values |
	random := Random seed: 42.
	values := OrderedCollection new.
	1 to: 2000
		do: 
			[:each |
			values
				add: each * 0.00005;
				add: each * -0.00005].
	1 to: 2000
		do: [:each | values add: (random next - 0.5) * (10 raisedTo: each \\ 7)].
	values
		addAll: #(0.00015 -0.00005 0.5 12.0 1.0e20 -1.0e16 123456789.12345 0);
		add: 1 / 20000;
		add: -3 / 20000;
		add: 1 / 3.
	values do: 
			[:each |
			self assert: (GtPdfwReal tenThousandthsOf: each)
				equals: (each asFraction * 10000) rounded].
	^values
]

{ #category : 'examples' }
GtPdfwValueExamples >> referencesNullAndBooleans [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwReference number: 12.
			'12 0 R'}.

			{GtPdfwNull value.
			'null'}.

			{GtPdfwBoolean true.
			'true'}.

			{GtPdfwBoolean false.
			'false'}}
]

{ #category : 'support' }
GtPdfwValueExamples >> replacedKeyDictionary [
	^(GtPdfwDictionary new)
		at: 'A' put: (GtPdfwInteger value: 1);
		at: 'B' put: (GtPdfwInteger value: 2);
		at: 'A' put: (GtPdfwInteger value: 3);
		yourself
]

{ #category : 'support' }
GtPdfwValueExamples >> sampleData [
	^(String new: 200 withAll: $a) asByteArray
]

{ #category : 'examples' }
GtPdfwValueExamples >> textStrings [
	<gtExample>
	^self assertValues: 
			{
			{GtPdfwLiteralString textString: 'Start'.
			'(Start)'}.

			{GtPdfwLiteralString textString: 'Grüße'.
			'(\376\377\000G\000r\000\374\000\337\000e)'}.

			{GtPdfwLiteralString textString: 'Ä'.
			'(\376\377\000\304)'}.

			{GtPdfwLiteralString textString: (String with: (Character value: 16r1F600)).
			'(\376\377\330=\336\000)'}.

			{GtPdfwLiteralString
				textString: 'tab' , (String with: Character tab) , 'here'.
			'(\376\377\000t\000a\000b\000\011\000h\000e\000r\000e)'}}
]

{ #category : 'support' }
GtPdfwValueExamples >> writerErrorOf: aBlock equals: aString [
	aBlock on: GtPdfwWriterError
		do: 
			[:anError |
			self assert: anError messageText equals: aString.
			^anError].
	self assert: false description: 'a GtPdfwWriterError was expected'
]

{ #category : 'examples' }
GtPdfwValueExamples >> writtenValuesCannotChange [
	<gtExample>
	| fileWriter dictionary kids reference |
	fileWriter := GtPdfwFileWriter
				on: (GtPdfwMemorySink mode: GtPdfwReadableMode new).
	kids := GtPdfwArray withAll: {GtPdfwInteger value: 1}.
	dictionary := (GtPdfwDictionary new)
				at: 'Kids' put: kids;
				yourself.
	reference := fileWriter reserve.
	self assert: dictionary isWritten not.
	fileWriter write: dictionary as: reference kind: 'Pages'.
	self assert: dictionary isWritten.
	self assert: kids isWritten.
	self writerErrorOf: [dictionary at: 'Count' put: (GtPdfwInteger value: 1)]
		equals: 'A dictionary cannot change after it has been written'.
	self writerErrorOf: [kids add: (GtPdfwInteger value: 2)]
		equals: 'An array cannot change after it has been written'.
	^dictionary
]
