"
I hold examples of the byte-level scan of the fixtures and of f2 bytes altered to have no %%EOF, no header or garbage after %%EOF: segments, cross-reference tables and streams, revisions, object streams and scan findings, and the parsing of single PDF values.
"
Class {
	#name : 'GtPdfiScanExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'support' }
GtPdfiScanExamples >> assertF7Scan: aScan [
	self assert: aScan file size equals: 501.
	self assert: (self objectsDescription: aScan)
		equals: '1 0 @15, 2 0 @64, 3 0 @121, 4 0 @225'.
	self assert: (self segmentsDescription: aScan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,224), ws [224,225), object 4 [225,337), ws [337,338), xref [338,447), trailer [447,480), ws [480,481), startxref [481,494), ws [494,495), eof [495,500), ws [500,501)'.
	self assert: aScan xrefSections first range start equals: 338.
	self assertStartxrefOf: aScan at: 481 pointsTo: 338.
	self assert: aScan findings isEmpty.
	^aScan
]

{ #category : 'support' }
GtPdfiScanExamples >> assertF8Scan: aScan [
	self assert: aScan file size equals: 464.
	self assert: (self objectsDescription: aScan)
		equals: '1 0 @15, 2 0 @64, 3 0 @121, 4 0 @225'.
	self assert: (self segmentsDescription: aScan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,224), ws [224,225), object 4 [225,300), ws [300,301), xref [301,410), trailer [410,443), ws [443,444), startxref [444,457), ws [457,458), eof [458,463), ws [463,464)'.
	self assert: aScan xrefSections first range start equals: 301.
	self assertStartxrefOf: aScan at: 444 pointsTo: 301.
	self assert: aScan findings isEmpty.
	^aScan
]

{ #category : 'support' }
GtPdfiScanExamples >> assertStartxrefOf: aScan at: anOffset pointsTo: aTarget [
	| startxref |
	startxref := aScan startxrefSegments
				detect: [:each | each range start = anOffset].
	self assert: startxref offset equals: aTarget.
	self assert: (aScan isXrefSectionStartAt: aTarget).
	^startxref
]

{ #category : 'support' }
GtPdfiScanExamples >> entriesDescription: aSection [
	^', '
		join: (aSection entries collect: 
					[:each |
					each number printString , ' ' , each kindName
						, (each isFree ifTrue: [''] ifFalse: [' ' , each declaredDescription])])
]

{ #category : 'examples' }
GtPdfiScanExamples >> f10Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f10-inline-images'.
	self assert: (self objectsDescription: scan)
		equals: '1 0 @15, 2 0 @64, 3 0 @121, 4 0 @225'.
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,224), ws [224,225), object 4 [225,400), ws [400,401), xref [401,510), trailer [510,543), ws [543,544), startxref [544,557), ws [557,558), eof [558,563), ws [563,564)'.
	self assert: scan xrefSections first range start equals: 401.
	self assertStartxrefOf: scan at: 544 pointsTo: 401.
	self assert: (scan table resolve: 4) value decoded size equals: 124.
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f12Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f12-ligatures'.
	self assert: scan file size equals: 1153.
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,246), ws [246,247), object 4 [247,365), ws [365,366), object 5 [366,546), ws [546,547), object 6 [547,949), ws [949,950), xref [950,1099), trailer [1099,1132), ws [1132,1133), startxref [1133,1146), ws [1146,1147), eof [1147,1152), ws [1152,1153)'.
	self assert: scan revisions size equals: 1.
	self assert: scan isLinearized not.
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f13Scan [
	<gtExample>
	| scan revision |
	scan := GtPdfiFixtures scan: 'f13-linearized'.
	self assert: scan file size equals: 1011.
	self assert: scan isLinearized.
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 4 [15,130), ws [130,131), xref [131,240), trailer [240,302), ws [302,303), startxref [303,314), ws [314,315), eof [315,320), ws [320,321), object 5 [321,369), ws [369,370), object 8 [370,457), ws [457,458), object 6 [458,583), ws [583,584), object 7 [584,675), ws [675,676), object 1 [676,732), ws [732,733), object 2 [733,829), ws [829,830), object 3 [830,879), ws [879,880), xref [880,969), trailer [969,990), ws [990,991), startxref [991,1004), ws [1004,1005), eof [1005,1010), ws [1010,1011)'.
	self assert: scan revisions size equals: 1.
	self
		assert: (scan segments collect: [:each | (scan revisionOf: each) index])
				asArray
		equals: (Array new: 30 withAll: 1) , #(0).
	revision := scan revisions first.
	self assert: revision eof range start equals: 1005.
	self assert: (revision trailer dictionary includesKey: 'Root').
	self assert: (revision trailer dictionary includesKey: 'Prev').
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f14Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f14-links'.
	self assert: scan file size equals: 956.
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,268), ws [268,269), object 4 [269,385), ws [385,386), object 5 [386,482), ws [482,483), object 6 [483,618), ws [618,619), object 7 [619,732), ws [732,733), xref [733,902), trailer [902,935), ws [935,936), startxref [936,949), ws [949,950), eof [950,955), ws [955,956)'.
	self assert: scan revisions size equals: 1.
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f15ToF18Scans [
	<gtExample>
	| scans |
	scans := #('f15-render-modes' 'f16-literal-eols' 'f17-direct-annotations' 'f18-object-gaps')
				collect: [:each | GtPdfiFixtures scan: each].
	self assert: (scans collect: [:each | each file size]) asArray
		equals: #(823 669 1150 659).
	self assert: (scans allSatisfy: [:each | each findings isEmpty]).
	self assert: (scans allSatisfy: [:each | each revisions size = 1]).
	^scans
]

{ #category : 'examples' }
GtPdfiScanExamples >> f19ZeroOffsetEntries [
	<gtExample>
	| scan findings |
	scan := GtPdfiFixtures scan: 'f19-deleted-rows'.
	self assert: scan file size equals: 695.
	findings := scan findings.
	self assert: findings size equals: 1.
	self assert: findings first class equals: GtPdfiZeroOffsetXrefEntryFinding.
	self assert: findings first severity equals: GtPdfiInfo new.
	self assert: findings first subject equals: scan xrefSections first.
	self
		assert: ((scan xrefSections first entries
				select: [:each | each isZeroOffset]) collect: [:each | each number])
				asArray
		equals: #(6 7).
	self assert: (scan table includesNumber: 6) not.
	self assert: (scan table includesNumber: 5).
	^findings first
]

{ #category : 'examples' }
GtPdfiScanExamples >> f1EmptyContentStream [
	<gtExample>
	| stream |
	stream := (self f1Scan table resolve: 4) value.
	self assert: stream isStream.
	self assert: stream raw size equals: 0.
	self assert: stream decoded isDecoded.
	self assert: stream decoded size equals: 0.
	^stream
]

{ #category : 'examples' }
GtPdfiScanExamples >> f1Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f1-minimal'.
	self assert: scan file size equals: 438.
	self assert: scan version equals: (GtPdfiVersion major: 1 minor: 4).
	self assert: scan revisions size equals: 1.
	self
		assert: ((scan segments select: [:each | each isEof])
				collect: [:each | each range start]) asArray
		equals: #(432).
	self assert: (self objectsDescription: scan)
		equals: '1 0 @15, 2 0 @64, 3 0 @121, 4 0 @225'.
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,224), ws [224,225), object 4 [225,274), ws [274,275), xref [275,384), trailer [384,417), ws [417,418), startxref [418,431), ws [431,432), eof [432,437), ws [437,438)'.
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f1XrefTable [
	<gtExample>
	| scan section |
	scan := self f1Scan.
	self assert: scan xrefSections size equals: 1.
	section := scan xrefSections first.
	self assert: section isTable.
	self assert: section range start equals: 275.
	self assert: (self entriesDescription: section)
		equals: '0 free, 1 in use @15, 2 in use @64, 3 in use @121, 4 in use @225'.
	self assert: section hasPrev not.
	self assert: (section entries allSatisfy: [:each | each isConsistent]).
	self assertStartxrefOf: scan at: 418 pointsTo: 275.
	self assert: section trailer equals: scan revisions first trailer.
	^section
]

{ #category : 'examples' }
GtPdfiScanExamples >> f20ToF22Scans [
	<gtExample>
	| scans |
	scans := #('f20-to-unicode' 'f21-simple-encodings' 'f22-apostrophe-a' 'f22-apostrophe-b')
				collect: [:each | GtPdfiFixtures scan: each].
	self assert: (scans collect: [:each | each file size]) asArray
		equals: #(2356 1686 654 660).
	self assert: (scans collect: [:each | each segments size]) asArray
		equals: #(28 30 18 18).
	self assert: (scans allSatisfy: [:each | each findings isEmpty]).
	self assert: (scans allSatisfy: [:each | each revisions size = 1]).
	^scans
]

{ #category : 'support' }
GtPdfiScanExamples >> f2Bytes [
	^GtPdfiFixtures sourceBytes: 'f2-shapes-and-text'
]

{ #category : 'examples' }
GtPdfiScanExamples >> f2Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f2-shapes-and-text'.
	self assert: scan file size equals: 655.
	self assert: scan revisions size equals: 1.
	self assert: (self objectsDescription: scan)
		equals: '1 0 @15, 2 0 @64, 3 0 @121, 4 0 @247, 5 0 @375'.
	self assert: (self segmentsDescription: scan)
		equals: self f2SegmentsDescription.
	self assert: scan xrefSections size equals: 1.
	self assert: scan xrefSections first range start equals: 472.
	self assert: scan xrefSections first entries size equals: 6.
	self assertStartxrefOf: scan at: 635 pointsTo: 472.
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'support' }
GtPdfiScanExamples >> f2SegmentsDescription [
	^'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,246), ws [246,247), object 4 [247,374), ws [374,375), object 5 [375,471), ws [471,472), xref [472,601), trailer [601,634), ws [634,635), startxref [635,648), ws [648,649), eof [649,654), ws [654,655)'
]

{ #category : 'examples' }
GtPdfiScanExamples >> f3PageInBothRevisions [
	<gtExample>
	| revisions pages |
	revisions := self f3Revisions.
	pages := revisions
				collect: [:each | each objects detect: [:object | object number = 3]].
	self assert: (pages first value at: 'Contents') printString equals: '4 0 R'.
	self assert: (pages second value at: 'Contents') printString
		equals: '[4 0 R 6 0 R]'.
	self assert: pages first revision equals: revisions first.
	self assert: pages second revision equals: revisions second.
	self assert: (pages first table resolve: 3) equals: pages second.
	^pages
]

{ #category : 'examples' }
GtPdfiScanExamples >> f3Revisions [
	<gtExample>
	| scan first second |
	scan := self f3Scan.
	first := scan revisions first.
	second := scan revisions second.
	self
		assert: (first objects collect: [:each | each number -> each range start])
				asArray
		equals: 
			{1 -> 15.
			2 -> 64.
			3 -> 121.
			4 -> 247.
			5 -> 375}.
	self
		assert: (first xrefSections collect: [:each | each range start]) asArray
		equals: #(472).
	self assert: first xrefSections first entries size equals: 6.
	self assert: first startxref offset equals: 472.
	self assert: first startxref range start equals: 635.
	self assert: first eof range start equals: 649.
	self
		assert: (second objects collect: [:each | each number -> each range start])
				asArray
		equals: 
			{3 -> 655.
			6 -> 789}.
	self
		assert: (second xrefSections collect: [:each | each range start]) asArray
		equals: #(862).
	self assert: (self entriesDescription: second xrefSections first)
		equals: '3 in use @655, 6 in use @789'.
	self assert: second xrefSections first prevOffset equals: 472.
	self assert: second startxref offset equals: 862.
	self assert: second startxref range start equals: 959.
	self assert: second eof range start equals: 973.
	self assertStartxrefOf: scan at: 635 pointsTo: 472.
	self assertStartxrefOf: scan at: 959 pointsTo: 862.
	^scan revisions
]

{ #category : 'examples' }
GtPdfiScanExamples >> f3Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f3-incremental-update'.
	self assert: scan file size equals: 979.
	self assert: scan revisions size equals: 2.
	self
		assert: ((scan segments select: [:each | each isEof])
				collect: [:each | each range start]) asArray
		equals: #(649 973).
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,246), ws [246,247), object 4 [247,374), ws [374,375), object 5 [375,471), ws [471,472), xref [472,601), trailer [601,634), ws [634,635), startxref [635,648), ws [648,649), eof [649,654), ws [654,655), object 3 [655,788), ws [788,789), object 6 [789,861), ws [861,862), xref [862,915), trailer [915,958), ws [958,959), startxref [959,972), ws [972,973), eof [973,978), ws [978,979)'.
	self
		assert: (scan segments collect: [:each | (scan revisionOf: each) index])
				asArray
		equals: (Array new: 17 withAll: 1) , (Array new: 11 withAll: 2) , #(0).
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f4Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f4-broken-xref-offsets'.
	self assert: (self segmentsDescription: scan)
		equals: self f2SegmentsDescription.
	self assert: (self objectsDescription: scan)
		equals: '1 0 @15, 2 0 @64, 3 0 @121, 4 0 @247, 5 0 @375'.
	self assert: scan xrefSections first range start equals: 472.
	self assert: (self entriesDescription: scan xrefSections first)
		equals: '0 free, 1 in use @22, 2 in use @71, 3 in use @128, 4 in use @254, 5 in use @382'.
	self assert: scan findings size equals: 6.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f4StartxrefMismatchFinding [
	<gtExample>
	| scan findings finding |
	scan := self f4Scan.
	findings := scan findingsOfClass: GtPdfiStartxrefMismatchFinding.
	self assert: findings size equals: 1.
	finding := findings first.
	self assert: finding subject isStartxref.
	self assert: finding subject range start equals: 635.
	self assert: finding subject offset equals: 479.
	self assert: (scan isXrefSectionStartAt: 479) not.
	self assert: (scan isXrefSectionStartAt: 472).
	^finding
]

{ #category : 'examples' }
GtPdfiScanExamples >> f4XrefDriftFindings [
	<gtExample>
	| findings first |
	findings := self f4Scan findingsOfClass: GtPdfiXrefOffsetDriftFinding.
	self assert: findings size equals: 5.
	self assert: (findings collect: [:each | each subject number]) asArray
		equals: #(1 2 3 4 5).
	first := findings first.
	self assert: first subject offset equals: 22.
	self assert: first subject objectSegmentOffsets asArray equals: #(15).
	self assert: first severity equals: GtPdfiError new.
	self assert: first range equals: first subject range.
	^findings
]

{ #category : 'examples' }
GtPdfiScanExamples >> f5Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f5-form-and-widget'.
	self
		assert: (scan objectSegments collect: [:each | each range start]) asArray
		equals: #(15 148 205 351 432 529 650 802).
	self
		assert: (scan objectSegments collect: [:each | each object number]) asArray
		equals: #(1 2 3 4 5 6 7 8).
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,147), ws [147,148), object 2 [148,204), ws [204,205), object 3 [205,350), ws [350,351), object 4 [351,431), ws [431,432), object 5 [432,528), ws [528,529), object 6 [529,649), ws [649,650), object 7 [650,801), ws [801,802), object 8 [802,1004), ws [1004,1005), xref [1005,1194), trailer [1194,1227), ws [1227,1228), startxref [1228,1242), ws [1242,1243), eof [1243,1248), ws [1248,1249)'.
	self assert: scan xrefSections first range start equals: 1005.
	self assert: scan xrefSections first entries size equals: 9.
	self assertStartxrefOf: scan at: 1228 pointsTo: 1005.
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f6ObjectStreamMembers [
	<gtExample>
	| scan segment decoded members |
	scan := self f6Scan.
	segment := scan objectSegments at: 3.
	decoded := segment object value decoded.
	self assert: decoded isDecoded.
	members := segment members.
	self assert: (members collect: [:each | each number]) asArray
		equals: #(2 3).
	self assert: (members allSatisfy: [:each | each range source == decoded]).
	self
		assert: (members collect: [:each | each range start -> each range stop])
				asArray
		equals: 
			{9 -> 50.
			51 -> 139}.
	self assert: (members collect: [:each | each location index]) asArray
		equals: #(0 1).
	self
		assert: (members allSatisfy: [:each | each location streamNumber = 5]).
	self
		assert: (members allSatisfy: [:each | each revision = scan revisions first]).
	self assert: ((members first value at: 'Type') isName: 'Pages').
	self assert: (scan table resolve: 2) equals: members first.
	self assert: (scan xrefSections first entries at: 3) target
		equals: members first.
	^members
]

{ #category : 'examples' }
GtPdfiScanExamples >> f6Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f6-object-streams'.
	self assert: scan version equals: (GtPdfiVersion major: 1 minor: 5).
	self assert: (self objectsDescription: scan)
		equals: '1 0 @15, 4 0 @64, 5 0 @162, 6 0 @375'.
	self assert: (((scan objectSegments at: 3) object value at: 'Type')
				isName: 'ObjStm').
	self
		assert: (((scan objectSegments at: 3) object value at: 'N') integerOr: 0)
		equals: 2.
	self assert: (((scan objectSegments at: 4) object value at: 'Type')
				isName: 'XRef').
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 4 [64,161), ws [161,162), object 5 [162,374), ws [374,375), object 6 [375,527), ws [527,528), startxref [528,541), ws [541,542), eof [542,547), ws [547,548)'.
	self assertStartxrefOf: scan at: 528 pointsTo: 375.
	self assert: scan table numbers asArray equals: #(1 2 3 4 5 6).
	self assert: scan findings isEmpty.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f6XrefStream [
	<gtExample>
	| scan section stream |
	scan := self f6Scan.
	self assert: scan xrefSections size equals: 1.
	section := scan xrefSections first.
	self assert: section isTable not.
	self assert: section object number equals: 6.
	self assert: section range start equals: 375.
	stream := section object value.
	self assert: (stream at: 'W') printString equals: '[1 4 1]'.
	self assert: ((stream at: 'Filter') isName: 'FlateDecode').
	self assert: (stream at: 'DecodeParms') isNull.
	self assert: (self entriesDescription: section)
		equals: '0 free, 1 in use @15, 2 compressed in object stream 5 index 0, 3 compressed in object stream 5 index 1, 4 in use @64, 5 in use @162, 6 in use @375'.
	self assert: (section entries allSatisfy: [:each | each isConsistent]).
	self assert: scan revisions first trailer dictionary
		equals: stream dictionary.
	self assert: scan revisions first trailer range
		equals: section object range.
	^section
]

{ #category : 'examples' }
GtPdfiScanExamples >> f7aScan [
	<gtExample>
	^self assertF7Scan: (GtPdfiFixtures scan: 'f7-moved-a')
]

{ #category : 'examples' }
GtPdfiScanExamples >> f7bScan [
	<gtExample>
	^self assertF7Scan: (GtPdfiFixtures scan: 'f7-moved-b')
]

{ #category : 'examples' }
GtPdfiScanExamples >> f8aScan [
	<gtExample>
	^self assertF8Scan: (GtPdfiFixtures scan: 'f8-changed-a')
]

{ #category : 'examples' }
GtPdfiScanExamples >> f8bScan [
	<gtExample>
	^self assertF8Scan: (GtPdfiFixtures scan: 'f8-changed-b')
]

{ #category : 'examples' }
GtPdfiScanExamples >> f9DecodeFailure [
	<gtExample>
	| scan object finding |
	scan := self f9Scan.
	object := scan table resolve: 5.
	self assert: ((object value at: 'Filter') isName: 'FlateDecode').
	self assert: object value decoded isDecoded not.
	finding := scan findings first.
	self assert: finding class equals: GtPdfiStreamDecodeFailedFinding.
	self assert: finding subject equals: object.
	self assert: finding severity equals: GtPdfiWarning new.
	^finding
]

{ #category : 'examples' }
GtPdfiScanExamples >> f9OneElementFilterArray [
	<gtExample>
	| stream |
	stream := (self f9Scan table resolve: 4) value.
	self assert: (stream at: 'Filter') printString equals: '[/FlateDecode]'.
	self assert: stream decoded isDecoded.
	self assert: stream decoded size equals: 25.
	self assert: stream decoded latin1String
		equals: '0 1 0 rg 20 20 40 40 re f'.
	^stream
]

{ #category : 'examples' }
GtPdfiScanExamples >> f9Scan [
	<gtExample>
	| scan |
	scan := GtPdfiFixtures scan: 'f9-predictor-and-filters'.
	self assert: scan version equals: (GtPdfiVersion major: 1 minor: 5).
	self assert: (self objectsDescription: scan)
		equals: '1 0 @15, 2 0 @64, 3 0 @121, 4 0 @225, 5 0 @325, 6 0 @417'.
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,224), ws [224,225), object 4 [225,324), ws [324,325), object 5 [325,416), ws [416,417), object 6 [417,611), ws [611,612), startxref [612,625), ws [625,626), eof [626,631), ws [631,632)'.
	self assert: (scan segments noneSatisfy: [:each | each kindName = 'xref']).
	self assertStartxrefOf: scan at: 612 pointsTo: 417.
	self assert: scan findings size equals: 1.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> f9XrefStreamWithPredictor [
	<gtExample>
	| section stream |
	section := self f9Scan xrefSections first.
	stream := section object value.
	self assert: section object number equals: 6.
	self assert: (stream at: 'W') printString equals: '[1 4 1]'.
	self assert: ((stream at: 'Filter') isName: 'FlateDecode').
	self assert: (stream at: 'DecodeParms') printString
		equals: '<< /Predictor 12 /Columns 6 >>'.
	self assert: (ZLibReadStream on: stream raw) upToEnd size equals: 49.
	self assert: stream decoded size equals: 42.
	self assert: (self entriesDescription: section)
		equals: '0 free, 1 in use @15, 2 in use @64, 3 in use @121, 4 in use @225, 5 in use @325, 6 in use @417'.
	self assert: (section entries allSatisfy: [:each | each isConsistent]).
	^section
]

{ #category : 'support' }
GtPdfiScanExamples >> objectsDescription: aScan [
	^', '
		join: (aScan objectSegments collect: 
					[:each |
					each object number printString , ' ' , each object generation printString
						, ' @' , each range start printString])
]

{ #category : 'support' }
GtPdfiScanExamples >> parse: aString [
	^(GtPdfiObjectParser
		on: (GtPdfiFile bytes: aString asByteArray name: 'example'))
			parseValueAt: 0
]

{ #category : 'examples' }
GtPdfiScanExamples >> parseFailure [
	<gtExample>
	| failure |
	failure := 
			[self parse: '<< /A >>'.
			GtPdfiNoData new] on: GtPdfiParseFailure
					do: [:error | error].
	self assert: failure class equals: GtPdfiParseFailure.
	self assert: failure position equals: 6.
	^failure
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedArrayWithComment [
	<gtExample>
	| value |
	value := self
				parse: '[1 % a comment' , (String with: Character lf) , ' 2]'.
	self assert: (value items collect: [:each | each integerOr: 0]) asArray
		equals: #(1 2).
	^value
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedDictionary [
	<gtExample>
	| source value |
	source := '<< /Type /Page /Count 3 /Kids [1 0 R] /Flag true /Nothing null >>'.
	value := self parse: source.
	self assert: value isDictionary.
	self assert: value keys asArray
		equals: #('Type' 'Count' 'Kids' 'Flag' 'Nothing').
	self assert: ((value at: 'Type') isName: 'Page').
	self assert: ((value at: 'Count') integerOr: 0) equals: 3.
	self assert: (value at: 'Kids') items first number equals: 1.
	self assert: (value at: 'Flag') value.
	self assert: (value at: 'Nothing') isNull.
	self assert: (value at: 'Missing') isNull.
	self assert: value range start equals: 0.
	self assert: value range stop equals: source size.
	^value
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedHexString [
	<gtExample>
	| value |
	value := self parse: '<48 69 7>'.
	self assert: value bytes equals: #[16r48 16r69 16r70].
	self assert: value hex equals: '486970'.
	^value
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedLiteralString [
	<gtExample>
	| value |
	value := self parse: '(a\(b\)\101\n(x) \\ \
end)'.
	self assert: value kindName equals: 'string'.
	self assert: value bytes asString
		equals: 'a(b)A' , (String with: Character lf) , '(x) \ end'.
	^value
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedLiteralStringWithCarriageReturn [
	"INSTRUCTIONS §6.3: unescaped EOLs stay as they are, as MuPDF reads them (f16)"
	<gtExample>
	| value |
	value := self
				parse: '(a' , (String with: Character cr with: Character lf) , 'b'
						, (String with: Character cr) , 'c)'.
	self assert: value bytes asString
		equals: 'a' , (String with: Character cr with: Character lf) , 'b'
				, (String with: Character cr) , 'c'.
	^value
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedNameWithEscape [
	<gtExample>
	| value |
	value := self parse: '/A#20B'.
	self assert: (value isName: 'A B').
	self assert: value range stop equals: 6.
	^value
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedNumbers [
	<gtExample>
	| value |
	value := self parse: '[-.5 4. +3 0 -12 3.25]'.
	self assert: (value items collect: [:each | each kindName]) asArray
		equals: #('real' 'real' 'integer' 'integer' 'integer' 'real').
	self assert: (value items collect: [:each | each numberOr: 0]) asArray
		equals: #(-0.5 4.0 3 0 -12 3.25).
	self assert: (value items collect: [:each | each range start]) asArray
		equals: #(1 5 8 11 13 17).
	^value
]

{ #category : 'examples' }
GtPdfiScanExamples >> parsedReference [
	<gtExample>
	| value reference |
	value := self parse: '[12 0 R 5 7]'.
	self assert: value items size equals: 3.
	reference := value items first.
	self assert: reference kindName equals: 'reference'.
	self assert: reference number equals: 12.
	self assert: reference generation equals: 0.
	self assert: reference range start equals: 1.
	self assert: reference range stop equals: 7.
	self
		assert: (value items allButFirst collect: [:each | each integerOr: 0])
				asArray
		equals: #(5 7).
	^reference
]

{ #category : 'examples' }
GtPdfiScanExamples >> s1NoEofScan [
	<gtExample>
	| bytes scan |
	bytes := self f2Bytes allButLast: 6.
	self assert: bytes size equals: 649.
	scan := GtPdfiScanner scan: (GtPdfiFile bytes: bytes name: 'S1 no %%EOF').
	self assert: (self segmentsDescription: scan)
		equals: 'header [0,15), object 1 [15,63), ws [63,64), object 2 [64,120), ws [120,121), object 3 [121,246), ws [246,247), object 4 [247,374), ws [374,375), object 5 [375,471), ws [471,472), xref [472,601), trailer [601,634), ws [634,635), startxref [635,648), ws [648,649)'.
	self assert: scan revisions size equals: 1.
	self assert: scan revisions first range start equals: 0.
	self assert: scan revisions first range stop equals: 649.
	self assert: scan revisions first segments size equals: scan segments size.
	self assert: (scan findings collect: [:each | each class]) asArray
		equals: {GtPdfiMissingEofFinding}.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> s2NoHeaderScan [
	<gtExample>
	| bytes scan |
	bytes := self f2Bytes copy.
	bytes
		replaceFrom: 1
		to: 15
		with: (ByteArray new: 15 withAll: 32).
	scan := GtPdfiScanner scan: (GtPdfiFile bytes: bytes name: 'S2 no header').
	self assert: scan version class equals: GtPdfiNoVersion.
	self assert: (self segmentsDescription: scan)
		equals: 'ws [0,15)'
				, (self f2SegmentsDescription allButFirst: 'header [0,15)' size).
	self assert: (scan findings collect: [:each | each class]) asArray
		equals: {GtPdfiMissingHeaderFinding}.
	^scan
]

{ #category : 'examples' }
GtPdfiScanExamples >> s3GarbageAfterEofScan [
	<gtExample>
	| bytes scan segment |
	bytes := self f2Bytes , 'garbage' asByteArray , #[10].
	self assert: bytes size equals: 663.
	scan := GtPdfiScanner
				scan: (GtPdfiFile bytes: bytes name: 'S3 garbage after %%EOF').
	self assert: (self segmentsDescription: scan)
		equals: self f2SegmentsDescription , ', unrecognized [655,663)'.
	segment := scan segments last.
	self assert: (scan revisionOf: segment) isRevision not.
	self assert: scan revisions size equals: 1.
	self assert: (scan findings collect: [:each | each class]) asArray
		equals: {GtPdfiUnrecognizedBytesFinding}.
	self assert: scan findings first subject equals: segment.
	^scan
]

{ #category : 'support' }
GtPdfiScanExamples >> segmentsDescription: aScan [
	^', '
		join: (aScan segments collect: 
					[:each |
					each label , ' [' , each range start printString , ','
						, each range stop printString , ')'])
]
