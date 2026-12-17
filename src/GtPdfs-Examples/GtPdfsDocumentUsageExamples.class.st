"
I am the examples of the features found in read documents.
"
Class {
	#name : 'GtPdfsDocumentUsageExamples',
	#superclass : 'Object',
	#category : 'GtPdfs-Examples',
	#package : 'GtPdfs-Examples'
}

{ #category : 'examples' }
GtPdfsDocumentUsageExamples >> documentFeaturesView [
	"The PDF features view that GtPdfs adds to every read document"
	<gtExample>
	| document view |
	document := GtPdfiFixtures document: 'f2-shapes-and-text'.
	view := document gtPdfFeaturesFor: GtPhlowView empty.
	GtPhlowViewTester new assertObject: document withViews: {view}.
	^view
]

{ #category : 'examples' }
GtPdfsDocumentUsageExamples >> pdfA2bDocument [
	"A file the writer writes as PDF/A-2b, read without a backend"
	<gtExample>
	^GtPdfiDocument
		bytes: GtPdfwConformanceExamples new pdfA2bEmptyPage bytes
		name: 'PDF/A-2b'
		backend: GtPdfiNoBackend new
]

{ #category : 'examples' }
GtPdfsDocumentUsageExamples >> pdfA2bUsage [
	"ISO 19005-2 §6.6.4: a file the writer writes in PDF/A-2b names its part and level in the XMP metadata, and has an sRGB output intent"
	<gtExample>
	| usage |
	usage := GtPdfsDocumentUsage document: self pdfA2bDocument.
	self assert: (usage usesConformancePart: '2' level: 'B').
	self assert: (usage usesType: 'Metadata' subtype: 'XML').
	self assert: (usage usesType: 'OutputIntent' subtype: 'GTS_PDFA1').
	self assert: (usage usesKey: 'DestOutputProfile' inType: 'OutputIntent').
	^usage
]

{ #category : 'examples' }
GtPdfsDocumentUsageExamples >> shapesAndTextFeatures [
	"The catalog features a document uses, found by each feature in the usage of the document"
	<gtExample>
	| features keys |
	features := GtPdfsSpecification iso32000
				featuresUsedBy: self shapesAndTextUsage.
	keys := features collect: [:each | each key].
	self assert: (keys includes: 'operator re').
	self assert: (keys includes: 'object Font Type1').
	self assert: (keys includes: 'entry Trailer /Root').
	self assert: (keys includes: 'conformance PDF/A-2b') not.
	^features
]

{ #category : 'examples' }
GtPdfsDocumentUsageExamples >> shapesAndTextUsage [
	"The features of a fixture: the operators of its page, its implied and explicit object types, its colour space and its cross-reference table"
	<gtExample>
	| usage |
	usage := GtPdfsDocumentUsage
				document: (GtPdfiFixtures document: 'f2-shapes-and-text').
	self assert: (usage usesOperator: 're').
	self assert: (usage usesOperator: 'Tj').
	self assert: (usage usesType: 'Catalog').
	self assert: (usage usesType: 'Font' subtype: 'Type1').
	self assert: (usage usesKey: 'MediaBox' inType: 'Page').
	self assert: (usage usesColorSpace: 'DeviceRGB').
	self assert: (usage usesFileStructure: 'xref table').
	self assert: (usage usesFileStructure: 'xref stream') not.
	^usage
]

{ #category : 'examples' }
GtPdfsDocumentUsageExamples >> xmpValues [
	"Both forms of an XMP property, an attribute and an element; metadata without the pdfaid schema names no conformance"
	<gtExample>
	| usage other |
	usage := GtPdfsDocumentUsage new.
	usage
		addMetadata: '<rdf:Description pdfaid:part="2" pdfaid:conformance="b"/>'.
	self assert: (usage usesConformancePart: '2' level: 'B').
	usage
		addMetadata: '<pdfaid:part>3</pdfaid:part><pdfaid:conformance>A</pdfaid:conformance>'.
	self assert: (usage usesConformancePart: '3' level: 'A').
	other := GtPdfsDocumentUsage new.
	other addMetadata: '<dc:title>no PDF/A</dc:title>'.
	self assert: other conformances isEmpty.
	^usage
]
