"
I show images and forms: raster and JPEG images, soft masks, images and forms shared between pages, and form records checked by the oracle.
"
Class {
	#name : 'GtPdfwImageExamples',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'support' }
GtPdfwImageExamples >> assert: aContentRecord content: aString md5: anMd5String [
	self assert: aContentRecord content size equals: aString size.
	self assert: aContentRecord content asString
		equals: aString withUnixLineEndings.
	self assert: (self md5Of: aContentRecord content) equals: anMd5String
]

{ #category : 'support' }
GtPdfwImageExamples >> dictionaryLinesOf: aNumber in: anExecution [
	"The lines of an object's dictionary, up to the line before stream"
	| lines |
	lines := (self objectBytesOf: aNumber in: anExecution) asString lines.
	^(lines copyFrom: 1 to: (lines indexOf: 'stream') - 1) asArray
]

{ #category : 'support' }
GtPdfwImageExamples >> errorOf: aBlock [
	^
	[aBlock value.
	self assert: false description: 'an error of the writer was expected']
			on: GtPdfwWriterError , GtPdfwUnsupportedImageError , GtPdfwCommandError
			do: [:anError | anError]
]

{ #category : 'support' }
GtPdfwImageExamples >> executionOfPages: anArrayOfBlocks [
	| script |
	script := GtPdfwScript new.
	anArrayOfBlocks do: [:each | script page: GtPdfwPageSize a4 do: each].
	^script execution
]

{ #category : 'support' }
GtPdfwImageExamples >> fileWriterOf: anExecution [
	^anExecution target documentWriter fileWriter
]

{ #category : 'examples' }
GtPdfwImageExamples >> formInAForm [
	<gtExample>
	| inner outer error |
	inner := GtPdfwForm bounds: (0 @ 0 extent: 10 @ 10)
				do: [:page | page fillRectangle: (0 @ 0 extent: 10 @ 10)].
	outer := GtPdfwForm bounds: (0 @ 0 extent: 10 @ 10)
				do: [:page | page form: inner transform: GtPdfwMatrix identity].
	error := self errorOf: 
					[self executionOfPages: 
							{[:page | page form: outer transform: GtPdfwMatrix identity]}].
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason equals: 'inside a form'.
	self assert: error command class equals: GtPdfwFormCommand.
	^error
]

{ #category : 'examples' }
GtPdfwImageExamples >> formStartsFromUnknownState [
	"WRITER.md §W6.4: in a form the first value of each state parameter is always written, even the PDF initial one"
	<gtExample>
	| form execution |
	form := GtPdfwForm bounds: (0 @ 0 extent: 10 @ 10)
				do: 
					[:page |
					page
						fillRectangle: (0 @ 0 extent: 10 @ 10);
						strokeRectangle: (0 @ 0 extent: 10 @ 10)].
	execution := self
				executionOfPages: {[:page | page form: form transform: GtPdfwMatrix identity]}.
	self
		assert: (execution records first commandRecords at: 2) formRecord content
				asString
		equals: '% 1 fill rect 0 0 10 10 rgb 0 0 0
/GS1 gs
0 0 0 rg
0 0 10 10 re
f
% 2 stroke rect 0 0 10 10 rgb 0 0 0 width 1
/GS2 gs
0 0 0 RG
1 w
0 J
0 j
[] 0 d
0 0 10 10 re
S
'
				withUnixLineEndings.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwImageExamples >> formUsedTwice [
	"WRITER.md §W5.5: a form used twice is one object; its commands run at its first form command, start from an unknown state and number their comment lines within the form"
	<gtExample>
	| form execution formRecord |
	form := self shapesForm.
	execution := self executionOfPages: 
					{
					[:page |
					page
						form: form transform: (GtPdfwMatrix translation: 100 @ 700);
						form: form transform: GtPdfwMatrix identity].

					[:page |
					page
						form: form transform: (GtPdfwMatrix scale: 2);
						image: self translucentRasterImage in: (300 @ 300 extent: 30 @ 20)]}.
	self assert: execution records first content asString
		equals: '% 2 form 3 commands matrix 1 0 0 1 100 700
q
1 0 0 1 100 700 cm
/Fm1 Do
Q
% 3 form 3 commands matrix 1 0 0 1 0 0
q
/Fm1 Do
Q
'
				withUnixLineEndings.
	formRecord := (execution records first commandRecords at: 2) formRecord.
	self assert: formRecord content asString
		equals: '% 1 fill rect 0 0 100 50 rgb 0 0 1
/GS1 gs
0 0 1 rg
0 0 100 50 re
f
% 2 text "Form" SourceSansPro-Regular 12 at 10 20 rgb 1 1 1
1 1 1 rg
BT
/F1 12 Tf
1 0 0 1 10 20 Tm
<0001000200030004> Tj
ET
% 3 image 3x2 in 70 10 24 16
q
24 0 0 16 70 10 cm
/Im1 Do
Q
'
				withUnixLineEndings.
	self
		assert: (formRecord commandRecords collect: 
					[:each |
					
					{each index.
					each intervalText.
					each operators asArray}])
				asArray
		equals: #(#(1 '1 to: 68' #('gs' 'rg' 're' 'f')) #(2 '69 to: 192' #('rg' 'BT' 'Tf' 'Tm' 'Tj' 'ET')) #(3 '193 to: 252' #('q' 'cm' 'Do' 'Q'))).
	self assert: formRecord formReference number equals: 5.
	self
		assert: (execution records first commandRecords at: 3) formRecord class
		equals: GtPdfwNoFormRecord.
	self assert: execution records first formRecords size equals: 1.
	self assert: execution records second formRecords isEmpty.
	self assert: execution records second content asString
		equals: '% 6 form 3 commands matrix 2 0 0 2 0 0
q
2 0 0 2 0 0 cm
/Fm1 Do
Q
% 7 image 3x2 in 300 300 30 20
q
30 0 0 20 300 300 cm
/Im1 Do
Q
'
				withUnixLineEndings.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Form') #(6 'ExtGState') #(12 'Image') #(13 'SoftMask') #(3 'Page') #(15 'Content') #(14 'Page') #(7 'Font') #(8 'CIDFont') #(9 'FontDescriptor') #(10 'FontFile') #(11 'ToUnicode') #(2 'Pages') #(1 'Catalog')).
	self assert: ((self dictionaryLinesOf: 5 in: execution) copyFrom: 3 to: 6)
				asArray
		equals: #('/Type /XObject' '/Subtype /Form' '/BBox [0 0 100 50]' '/Resources << /ExtGState << /GS1 6 0 R >> /Font << /F1 7 0 R >> /XObject << /Im1 12 0 R >> >>').
	self
		assert: (execution target documentWriter fontResources first codes
				collect: [:each | each firstCommandIndex]) asArray
		equals: #(2 2 2 2).
	self
		assert: (execution target documentWriter xObjectEntries
				collect: [:each | each kind]) asArray
		equals: #('Form' 'Image').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwImageExamples >> formUsedTwiceWithMutool [
	"Oracle check 5 with mutool on the pages that draw a form; without mutool it answers not run"
	<gtExample>
	^GtPdfwOracle assertedCheckWithMutoolOf: self formUsedTwice
]

{ #category : 'examples' }
GtPdfwImageExamples >> formWithALink [
	"WRITER.md §W5.5: a form may not contain links, destinations or forms"
	<gtExample>
	| form error |
	form := GtPdfwForm bounds: (0 @ 0 extent: 10 @ 10)
				commands: 
					{GtPdfwLinkCommand rectangle: (0 @ 0 extent: 10 @ 10)
						target: (GtPdfwUriTarget uri: 'https://gtoolkit.com')}.
	error := self errorOf: 
					[self
						executionOfPages: {[:page | page form: form transform: GtPdfwMatrix identity]}].
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason equals: 'inside a form'.
	self assert: error command class equals: GtPdfwLinkCommand.
	^error
]

{ #category : 'examples' }
GtPdfwImageExamples >> formWithAnOpenGroup [
	<gtExample>
	| form error |
	form := GtPdfwForm bounds: (0 @ 0 extent: 10 @ 10)
				commands: 
					{GtPdfwBeginGroupCommand transform: GtPdfwMatrix identity
						clip: GtPdfwNoClip new}.
	error := self errorOf: 
					[self
						executionOfPages: {[:page | page form: form transform: GtPdfwMatrix identity]}].
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason equals: 'the groups of a form are not balanced'.
	^error
]

{ #category : 'examples' }
GtPdfwImageExamples >> grayJpeg [
	"WRITER.md §W5.4: one component is /DeviceGray"
	<gtExample>
	| image |
	image := GtPdfwJpegImage bytes: (self jpegBytesWithComponents: 1).
	self assert: image componentCount equals: 1.
	self assert: image colorSpaceName equals: 'DeviceGray'.
	^image
]

{ #category : 'examples' }
GtPdfwImageExamples >> imageOutsidePage [
	"WRITER.md §W6.2: an image command is valid only inside a page"
	<gtExample>
	| error |
	error := self errorOf: 
					[(GtPdfwScript
						commands: {GtPdfwImageCommand image: self tinyJpeg in: (0 @ 0 extent: 1 @ 1)})
							execution].
	self assert: error class equals: GtPdfwCommandError.
	self assert: error reason equals: 'outside a page'.
	^error
]

{ #category : 'support' }
GtPdfwImageExamples >> jpegBytesWithComponents: anInteger [
	"The tiny JPEG with another component count in its SOF0 marker (byte 99)"
	^(self tinyJpegBytes)
		at: 99 put: anInteger;
		yourself
]

{ #category : 'examples' }
GtPdfwImageExamples >> jpegOnTwoPages [
	"EXPECTED-FACTS W4.4: one image object for both pages, named /Im1 on each; fill alpha back to 1 before the image"
	<gtExample>
	| image execution |
	image := self tinyJpeg.
	execution := self executionOfPages: 
					{
					[:page |
					page
						fillColor: (Color red alpha: 0.5);
						fillRectangle: (72 @ 700 extent: 100 @ 50);
						image: image in: (72 @ 600 extent: 100 @ 100)].
					[:page | page image: image in: (72 @ 600 extent: 100 @ 100)]}.
	self
		assert: execution records first
		content: '% 2 fill rect 72 700 100 50 rgb 1 0 0 alpha 0.498
/GS1 gs
1 0 0 rg
72 700 100 50 re
f
% 3 image 1x1 in 72 600 100 100
/GS2 gs
q
100 0 0 100 72 600 cm
/Im1 Do
Q
'
		md5: '693D84B1D1799DC6A466361F288A3B45'.
	self
		assert: execution records second
		content: '% 6 image 1x1 in 72 600 100 100
q
100 0 0 100 72 600 cm
/Im1 Do
Q
'
		md5: '60F069773D965F36C65674441AA4020D'.
	GtPdfwFileWriterExamples assert: execution
		hasObjects: #(#(4 'Content' 15 '1036100C2BF6AB40C29F60BBCA8FC174') #(5 'ExtGState' 226 'D3E6FD34DB21B5F1D9CDD29794C02F26') #(6 'Image' 274 '4D7EB198F2217F9815F46049FDA17E30') #(7 'ExtGState' 606 '05DB96D0BC68132E4622D94FC1EF5AF3') #(3 'Page' 650 '7CF5956361E975F4AE151080CBF27699') #(9 'Content' 829 '8D7599EE91CA6D25BC5D28B91C01563D') #(8 'Page' 945 '83B60207A8C62C872C63A9E930FAF0FD') #(2 'Pages' 1085 '5CF73F7EE76BDF92CD5B46CDC3C95B93') #(1 'Catalog' 1148 '1F4FAAD23195E75198D65B00D9F478F7')).
	GtPdfwFileWriterExamples
		assert: execution
		fileSize: 1539
		md5: '71CCA0FA18711C4C265F6C2FCEF5BAC5'
		id: 'B15404A9985DFB516E3DC55532DF60A2'
		startxref: 1197.
	self assert: execution target documentWriter xObjectEntries size equals: 1.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwImageExamples >> jpegOnTwoPagesWithMutool [
	"Oracle check 5 with mutool on the JPEG pages; without mutool it answers not run"
	<gtExample>
	^GtPdfwOracle assertedCheckWithMutoolOf: self jpegOnTwoPages
]

{ #category : 'examples' }
GtPdfwImageExamples >> jpegPage [
	"EXPECTED-FACTS W4.3: the JPEG passes through with the same bytes; fill alpha is 1 at the start of the page, so no gs"
	<gtExample>
	| image execution |
	image := self tinyJpeg.
	execution := self executionOfPages: 
					{[:page | page image: image in: (72 @ 600 extent: 100 @ 100)]}.
	self
		assert: execution records first
		content: '% 2 image 1x1 in 72 600 100 100
q
100 0 0 100 72 600 cm
/Im1 Do
Q
'
		md5: '5CAD4368458CC279AA8F20EBFAF12489'.
	self assert: execution records first commandRecords second operators
		equals: #('q' 'cm' 'Do' 'Q').
	self assert: (self dictionaryLinesOf: 5 in: execution)
		equals: #('5 0 obj' '<<' '/Type /XObject' '/Subtype /Image' '/Width 1' '/Height 1' '/ColorSpace /DeviceRGB' '/BitsPerComponent 8' '/Length 169' '/Filter /DCTDecode' '>>').
	self assert: ((self objectBytesOf: 5 in: execution) asString
				includesSubstring: image bytes asString).
	GtPdfwFileWriterExamples assert: execution
		hasObjects: #(#(4 'Content' 15 '3238AE585D6A310E27F5A4E78A142CDF') #(5 'Image' 131 '9DEE5DF4688D1A51237EC7C133643F7D') #(3 'Page' 463 '4800E665DB7EE3C528EC84E919D11438') #(2 'Pages' 603 '19B7D269AC9DC0FB7179433B88F67163') #(1 'Catalog' 660 '1F4FAAD23195E75198D65B00D9F478F7')).
	GtPdfwFileWriterExamples
		assert: execution
		fileSize: 968
		md5: 'B51E3B621DAC0F830197A067FB6EA618'
		id: '0EC226AE4BBB9BADC5EF4BF98234EF4F'
		startxref: 709.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwImageExamples >> jpegWithAFillByte [
	"WRITER.md §W5.4: a fill byte (16rFF) before a marker is skipped, as ITU T.81 §B.1.1.2 allows"
	<gtExample>
	| bytes image |
	bytes := (self tinyJpegBytes first: 2) , #[255]
				, (self tinyJpegBytes allButFirst: 2).
	image := GtPdfwJpegImage bytes: bytes.
	self assert: image width equals: 1.
	self assert: image height equals: 1.
	self assert: image componentCount equals: 3.
	^image
]

{ #category : 'examples' }
GtPdfwImageExamples >> jpegWithFourComponents [
	"WRITER.md §W5.4: component counts other than 1 and 3 raise GtPdfwUnsupportedImageError"
	<gtExample>
	| error |
	error := self
				errorOf: [GtPdfwJpegImage bytes: (self jpegBytesWithComponents: 4)].
	self assert: error class equals: GtPdfwUnsupportedImageError.
	self assert: error messageText
		equals: 'A JPEG with 4 components is not supported (only 1 or 3)'.
	^error
]

{ #category : 'support' }
GtPdfwImageExamples >> md5Of: aByteArray [
	^(MD5 hashMessage: aByteArray) hex asUppercase
]

{ #category : 'examples' }
GtPdfwImageExamples >> notAJpeg [
	<gtExample>
	| error |
	error := self errorOf: [GtPdfwJpegImage bytes: #[137 80 78 71]].
	self assert: error class equals: GtPdfwUnsupportedImageError.
	self assert: error messageText
		equals: 'Not a JPEG: no start-of-image marker'.
	^error
]

{ #category : 'support' }
GtPdfwImageExamples >> objectBytesOf: aNumber in: anExecution [
	"The bytes of an object, from its number to the LF after endobj, read back from the file"
	| fileWriter entries entry index stop |
	fileWriter := self fileWriterOf: anExecution.
	entries := fileWriter writtenEntries.
	entry := entries detect: [:each | each number = aNumber].
	index := entries indexOf: entry.
	stop := index < entries size
				ifTrue: [(entries at: index + 1) offset]
				ifFalse: [fileWriter xrefOffset].
	^anExecution bytes copyFrom: entry offset + 1 to: stop
]

{ #category : 'support' }
GtPdfwImageExamples >> opaquePixelsForm [
	| form |
	form := Form extent: 3 @ 2 depth: 32.
	form fillColor: Color blue.
	form colorAt: 0 @ 0 put: Color red.
	^form
]

{ #category : 'examples' }
GtPdfwImageExamples >> opaqueRasterImage [
	"WRITER.md §W5.4: an opaque form gives RGB samples and no soft mask"
	<gtExample>
	| image |
	image := GtPdfwRasterImage form: self opaquePixelsForm.
	self assert: image width equals: 3.
	self assert: image height equals: 2.
	self assert: image samples
		equals: #[255 0 0 0 0 255 0 0 255 0 0 255 0 0 255 0 0 255].
	self assert: image softMask class equals: GtPdfwNoSoftMask.
	self assert: image identity
		equals: (GtPdfwImage
				identityOfKind: 'Raster'
				width: 3
				height: 2
				source: self opaquePixelsForm bits asByteArray).
	^image
]

{ #category : 'examples' }
GtPdfwImageExamples >> opaqueRasterPage [
	"WRITER.md §W5.4: the image object holds the compressed RGB samples, without /SMask"
	<gtExample>
	| execution |
	execution := self executionOfPages: 
					{[:page | page image: self opaqueRasterImage in: (100 @ 100 extent: 48 @ 32)]}.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Image') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self assert: ((self dictionaryLinesOf: 5 in: execution)
				reject: [:each | each beginsWith: '/Length'])
		equals: #('5 0 obj' '<<' '/Type /XObject' '/Subtype /Image' '/Width 3' '/Height 2' '/ColorSpace /DeviceRGB' '/BitsPerComponent 8' '/Filter /FlateDecode' '>>').
	self
		assert: execution records first commandRecords second command description
		equals: 'image 3x2 in 100 100 48 32'.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwImageExamples >> oracleRejectsOperatorsOfAnotherForm [
	"Oracle check 3 compares the operators of each form drawn on a recorded page with its form record: the records of one document do not fit the form of another"
	<gtExample>
	| other result formMismatches |
	other := self formStartsFromUnknownState.
	result := GtPdfwOracle
				check: other bytes
				pageCount: 1
				records: (self formUsedTwice records first: 1).
	self assert: result isSuccess not.
	formMismatches := result mismatches
				select: [:each | each description beginsWith: 'operators of the record of form'].
	self assert: formMismatches size equals: 1.
	self assert: formMismatches first checkNumber equals: 3.
	self assert: formMismatches first actual
		equals: 'gs rg re f gs RG w J j d re S'.
	^result
]

{ #category : 'examples' }
GtPdfwImageExamples >> pngRasterImage [
	"WRITER.md §W5.4: PNG bytes are read with PNGReadWriter; their identity is taken over the PNG bytes"
	<gtExample>
	| png image |
	png := ByteArray streamContents: 
					[:aStream |
					PNGReadWriter putForm: self translucentPixelsForm onStream: aStream].
	image := GtPdfwRasterImage pngBytes: png.
	self assert: image samples equals: self translucentRasterImage samples.
	self assert: image softMask samples
		equals: self translucentRasterImage softMask samples.
	self assert: image identity
		equals: (GtPdfwImage
				identityOfKind: 'Raster'
				width: 3
				height: 2
				source: png).
	^image
]

{ #category : 'examples' }
GtPdfwImageExamples >> rgbRasterImage [
	"WRITER.md §W5.4: 3 bytes per pixel, rows top to bottom, opaque"
	<gtExample>
	| image |
	image := GtPdfwRasterImage
				rgb: #[255 0 0 0 0 255]
				width: 2
				height: 1.
	self assert: image softMask class equals: GtPdfwNoSoftMask.
	self assert: (image asForm colorAt: 1 @ 0) equals: Color blue.
	self
		assert: (GtPdfwRasterImage
				rgb: #[1 2 3]
				width: 1
				height: 1
				identity: 'figure-key') identity
		equals: 'figure-key'.
	^image
]

{ #category : 'examples' }
GtPdfwImageExamples >> rgbSamplesOfTheWrongSize [
	<gtExample>
	| error |
	error := self errorOf: 
					[GtPdfwRasterImage
						rgb: #[1 2 3 4]
						width: 1
						height: 1].
	self assert: error class equals: GtPdfwWriterError.
	self assert: error messageText
		equals: 'RGB samples of 1x1 pixels need 3 bytes, not 4'.
	^error
]

{ #category : 'examples' }
GtPdfwImageExamples >> sameRasterImageOnTwoPages [
	"WRITER.md §W5.4: the same picture drawn twice is one object, also when it is built twice"
	<gtExample>
	| execution |
	execution := self executionOfPages: 
					{[:page | page image: self translucentRasterImage in: (0 @ 0 extent: 30 @ 20)].
					[:page | page image: self translucentRasterImage in: (0 @ 0 extent: 60 @ 40)]}.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Image') #(6 'SoftMask') #(3 'Page') #(8 'Content') #(7 'Page') #(2 'Pages') #(1 'Catalog')).
	self assert: (execution records second content asString lines at: 4)
		equals: '/Im1 Do'.
	self assert: (execution target documentWriter retainedState
				countOf: 'image identities')
		equals: 1.
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]

{ #category : 'examples' }
GtPdfwImageExamples >> shapesForm [
	"A form of a fill, a text and an image, built with a page builder"
	<gtExample>
	| form |
	form := GtPdfwForm bounds: (0 @ 0 extent: 100 @ 50)
				do: 
					[:page |
					page
						fillColor: Color blue;
						fillRectangle: (0 @ 0 extent: 100 @ 50);
						fillColor: Color white;
						font: GtPdfwFonts sansRegular size: 12;
						text: 'Form' at: 10 @ 20;
						image: self translucentRasterImage in: (70 @ 10 extent: 24 @ 16)].
	self assert: (form commands collect: [:each | each description])
		equals: #('fill rect 0 0 100 50 rgb 0 0 1' 'text "Form" SourceSansPro-Regular 12 at 10 20 rgb 1 1 1' 'image 3x2 in 70 10 24 16').
	self assert: form naturalSize equals: 100 @ 50.
	self
		assert: (GtPdfwFormCommand form: form transform: (GtPdfwMatrix scale: 2))
				bounds
		equals: (0 @ 0 corner: 200 @ 100).
	^form
]

{ #category : 'examples' }
GtPdfwImageExamples >> tinyJpeg [
	"EXPECTED-FACTS W4.3: the first SOF0 marker gives width 1, height 1, 3 components, so /DeviceRGB"
	<gtExample>
	| image |
	image := GtPdfwJpegImage bytes: self tinyJpegBytes.
	self assert: image bytes size equals: 169.
	self assert: (self md5Of: image bytes)
		equals: '8E895B29D5F87BA15DEED5199A019506'.
	self assert: image width equals: 1.
	self assert: image height equals: 1.
	self assert: image componentCount equals: 3.
	self assert: image colorSpaceName equals: 'DeviceRGB'.
	self assert: image naturalSize equals: (3 / 4) @ (3 / 4).
	self assert: image identity
		equals: (GtPdfwImage
				identityOfKind: 'Jpeg'
				width: 1
				height: 1
				source: self tinyJpegBytes).
	^image
]

{ #category : 'support' }
GtPdfwImageExamples >> tinyJpegBytes [
	"EXPECTED-FACTS W4.3: a 1×1 baseline JPEG, 3 components, mid gray, built by hand"
	^ByteArray
		readHexFrom: 'FFD8FFE000104A46494600010100000100010000FFDB00430001010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101FFC00011080001000103011100021100031100FFC40014000100000000000000000000000000000000FFC40014100100000000000000000000000000000000FFDA000C03010002000300003F0003FFD9'
]

{ #category : 'support' }
GtPdfwImageExamples >> translucentPixelsForm [
	"A 3×2 form: red, green, blue, then white, half-transparent black, black"
	| form |
	form := Form extent: 3 @ 2 depth: 32.
	form colorAt: 0 @ 0 put: Color red.
	form colorAt: 1 @ 0 put: Color green.
	form colorAt: 2 @ 0 put: Color blue.
	form colorAt: 0 @ 1 put: Color white.
	form colorAt: 1 @ 1 put: (Color black alpha: 0.5).
	form colorAt: 2 @ 1 put: Color black.
	^form
]

{ #category : 'examples' }
GtPdfwImageExamples >> translucentRasterImage [
	"WRITER.md §W5.4: a pixel that is not fully opaque gives a soft mask of the alpha samples"
	<gtExample>
	| image |
	image := GtPdfwRasterImage form: self translucentPixelsForm.
	self assert: image samples
		equals: #[255 0 0 0 255 0 0 0 255 255 255 255 0 0 0 0 0 0].
	self assert: image softMask class equals: GtPdfwSoftMask.
	self assert: image softMask samples equals: #[255 255 255 255 127 255].
	^image
]

{ #category : 'examples' }
GtPdfwImageExamples >> translucentRasterPage [
	"WRITER.md §W4.5 items 3–4, §W5.4: the soft mask is reserved after its image and written right after it"
	<gtExample>
	| execution |
	execution := self executionOfPages: 
					{[:page | page image: self translucentRasterImage in: (100 @ 100 extent: 48 @ 32)]}.
	GtPdfwFileWriterExamples assert: execution
		writes: #(#(4 'Content') #(5 'Image') #(6 'SoftMask') #(3 'Page') #(2 'Pages') #(1 'Catalog')).
	self assert: ((self dictionaryLinesOf: 5 in: execution) at: 9)
		equals: '/SMask 6 0 R'.
	self assert: ((self dictionaryLinesOf: 6 in: execution) first: 8) asArray
		equals: #('6 0 obj' '<<' '/Type /XObject' '/Subtype /Image' '/Width 3' '/Height 2' '/ColorSpace /DeviceGray' '/BitsPerComponent 8').
	GtPdfwOracle assertedCheckOf: execution.
	^execution
]
