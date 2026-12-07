"
I write a document as PDF/A-2b: an XMP metadata stream that repeats the information entries, and an sRGB output intent with the profile of GtPdfwSrgbProfile (WRITER.md §W5.11).
"
Class {
	#name : 'GtPdfwPdfA2b',
	#superclass : 'GtPdfwConformance',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwPdfA2b >> addEntriesTo: aCatalog information: anInformation fileWriter: aFileWriter [
	"WRITER.md §W5.11: the metadata stream, then the output profile, both written at finish before the catalog"
	| metadata profile |
	metadata := aFileWriter reserve.
	aFileWriter
		write: (self metadataStreamFor: anInformation)
		as: metadata
		kind: 'Metadata'.
	profile := aFileWriter reserve.
	aFileWriter
		write: self outputProfileStream
		as: profile
		kind: 'OutputProfile'.
	aCatalog at: 'Metadata' put: metadata.
	aCatalog at: 'OutputIntents'
		put: (GtPdfwArray withAll: {self outputIntentWithProfile: profile})
]

{ #category : 'checking' }
GtPdfwPdfA2b >> allowsNestingDepth: anInteger [
	"ISO 19005-2 §6.1.13: q nesting at most 28"
	^anInteger <= 28
]

{ #category : 'checking' }
GtPdfwPdfA2b >> checkMode: aWriteMode [
	"ISO 19005-2 §6.1.2: the header version is at most 1.7; §6.1.3: the trailer has an /ID"
	(#('1.4' '1.5' '1.6' '1.7') includes: aWriteMode headerVersion)
		ifFalse: 
			[GtPdfwWriterError
				signal: 'PDF/A-2 needs a header version of at most 1.7, not '
						, aWriteMode headerVersion].
	aWriteMode documentIdRule writesId
		ifFalse: [GtPdfwWriterError signal: 'PDF/A-2 needs a document /ID']
]

{ #category : 'writing' }
GtPdfwPdfA2b >> metadataStreamFor: anInformation [
	"ISO 19005-2 §6.6.2: an uncompressed XMP stream in UTF-8"
	^GtPdfwStream
		dictionary: ((GtPdfwDictionary new)
				at: 'Type' put: (GtPdfwName named: 'Metadata');
				at: 'Subtype' put: (GtPdfwName named: 'XML');
				yourself)
		data: (self xmpFor: anInformation) utf8Encoded
		encoding: GtPdfwPlainEncoding new
]

{ #category : 'writing' }
GtPdfwPdfA2b >> outputIntentWithProfile: aReference [
	"ISO 19005-2 §6.2.3: a PDF/A output intent whose profile is the sRGB profile, named by its ICC registry identifier"
	^(GtPdfwDictionary new)
		at: 'Type' put: (GtPdfwName named: 'OutputIntent');
		at: 'S' put: (GtPdfwName named: 'GTS_PDFA1');
		at: 'OutputConditionIdentifier'
			put: (GtPdfwLiteralString textString: 'sRGB IEC61966-2.1');
		at: 'RegistryName'
			put: (GtPdfwLiteralString textString: 'http://www.color.org');
		at: 'Info' put: (GtPdfwLiteralString textString: 'sRGB IEC61966-2.1');
		at: 'DestOutputProfile' put: aReference;
		yourself
]

{ #category : 'writing' }
GtPdfwPdfA2b >> outputProfileStream [
	^GtPdfwStream
		dictionary: ((GtPdfwDictionary new)
				at: 'N' put: (GtPdfwInteger value: 3);
				yourself)
		data: GtPdfwSrgbProfile new bytes
		encoding: GtPdfwFlateEncoding new
]

{ #category : 'printing' }
GtPdfwPdfA2b >> printOn: aStream [
	aStream nextPutAll: 'PDF/A-2b'
]

{ #category : 'writing' }
GtPdfwPdfA2b >> xmpFor: anInformation [
	"ISO 19005-2 §6.6.2.1 and §6.6.4: the packet names the part and the conformance level and repeats every entry of the information dictionary"
	^String streamContents: 
			[:aStream |
			aStream
				nextPutAll: '<?xpacket begin="';
				nextPut: (Character value: 16rFEFF);
				nextPutAll: '" id="W5M0MpCehiHzreSzNTczkc9d"?>'.
			#('<x:xmpmeta xmlns:x="adobe:ns:meta/">' '<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">' '<rdf:Description rdf:about="" xmlns:pdfaid="http://www.aiim.org/pdfa/ns/id/" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:pdf="http://ns.adobe.com/pdf/1.3/" xmlns:xmp="http://ns.adobe.com/xap/1.0/">' '<pdfaid:part>2</pdfaid:part>' '<pdfaid:conformance>B</pdfaid:conformance>')
				do: 
					[:each |
					aStream
						lf;
						nextPutAll: each].
			anInformation writeXmpPropertiesOn: aStream.
			#('</rdf:Description>' '</rdf:RDF>' '</x:xmpmeta>' '<?xpacket end="w"?>')
				do: 
					[:each |
					aStream
						lf;
						nextPutAll: each]]
]
