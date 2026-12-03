"
I hold showcase diffs of the document pairs stem-a.pdf and stem-b.pdf in the showcases folder beside the spec folder, built with mutool at raster scale 1, such as a typo fix, a rebranding or a moved address, with the page diffs, pixel diffs and single changes they show. They assert nothing and are marked noTest.
"
Class {
	#name : 'GtPdfiShowcaseExamples',
	#superclass : 'Object',
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'examples' }
GtPdfiShowcaseExamples >> addressMoved [
	<gtExample>
	<noTest>
	^self diffOf: '09-address-moved'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> addressMovedAddress [
	<gtExample>
	<noTest>
	^(self category: 'text moved' of: self addressMoved) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> addressMovedPageDiff [
	<gtExample>
	<noTest>
	^self addressMoved pageDiffs first
]

{ #category : 'support' }
GtPdfiShowcaseExamples >> category: aName of: aDocumentDiff [
	^aDocumentDiff pageDiffs first contentDiff changeCategories
		detect: [:each | each name = aName]
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> colourSpace [
	<gtExample>
	<noTest>
	^self diffOf: '15-colour-space'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> colourSpaceColourA [
	<gtExample>
	<noTest>
	^(self category: 'colour deleted' of: self colourSpace) changes first
		operationA
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> colourSpaceColourB [
	<gtExample>
	<noTest>
	^(self category: 'colour inserted' of: self colourSpace) changes first
		operationB
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> colourSpacePageDiff [
	<gtExample>
	<noTest>
	^self colourSpace pageDiffs first
]

{ #category : 'support' }
GtPdfiShowcaseExamples >> diffOf: aStem [
	| folder backend |
	folder := GtPdfiFixtures specDirectory parent / 'showcases'.
	backend := GtPdfiMutoolBackend rasterScale: 1.
	^GtPdfiDocumentDiff from: (self
				document: aStem , '-a.pdf'
				in: folder
				backend: backend)
		to: (self
				document: aStem , '-b.pdf'
				in: folder
				backend: backend)
]

{ #category : 'support' }
GtPdfiShowcaseExamples >> document: aName in: aFolder backend: aBackend [
	^GtPdfiDocument
		bytes: (aFolder / aName) binaryContents
		name: aName
		backend: aBackend
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> fontSubset [
	<gtExample>
	<noTest>
	^self diffOf: '12-font-subset'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> fontSubsetChangedText [
	<gtExample>
	<noTest>
	^(self category: 'text changed' of: self fontSubset) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> fontSubsetFontA [
	<gtExample>
	<noTest>
	^self fontSubsetChangedText operationA stateBefore font
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> fontSubsetFontB [
	<gtExample>
	<noTest>
	^self fontSubsetChangedText operationB stateBefore font
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> kerningTj [
	<gtExample>
	<noTest>
	^self diffOf: '11-kerning-tj'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> kerningTjPageDiff [
	<gtExample>
	<noTest>
	^self kerningTj pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> kerningTjPixelDiff [
	<gtExample>
	<noTest>
	^self kerningTj pageDiffs first pixelDiff
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> listItemRemoved [
	<gtExample>
	<noTest>
	^self diffOf: '07-list-item-removed'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> listItemRemovedPageDiff [
	<gtExample>
	<noTest>
	^self listItemRemoved pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> metadataOnly [
	<gtExample>
	<noTest>
	^self diffOf: '14-metadata-only'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> noBreakSpace [
	<gtExample>
	<noTest>
	^self diffOf: '03-no-break-space'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> noBreakSpaceChangedWord [
	<gtExample>
	<noTest>
	^(self category: 'text changed' of: self noBreakSpace) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> noBreakSpaceMovedWord [
	<gtExample>
	<noTest>
	^(self category: 'text moved' of: self noBreakSpace) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> noBreakSpacePageDiff [
	<gtExample>
	<noTest>
	^self noBreakSpace pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> numberPrecision [
	<gtExample>
	<noTest>
	^self diffOf: '13-number-precision'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> numberPrecisionMovedText [
	<gtExample>
	<noTest>
	^(self category: 'text moved' of: self numberPrecision) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> otherWriter [
	<gtExample>
	<noTest>
	^self diffOf: '16-other-writer'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> otherWriterDocumentA [
	<gtExample>
	<noTest>
	^self otherWriter documentA
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> otherWriterDocumentB [
	<gtExample>
	<noTest>
	^self otherWriter documentB
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> otherWriterPageDiff [
	<gtExample>
	<noTest>
	^self otherWriter pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> paragraphNewPage [
	<gtExample>
	<noTest>
	^self diffOf: '06-paragraph-new-page'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> paragraphNewPageMissingPage [
	<gtExample>
	<noTest>
	^self paragraphNewPage pageDiffs last
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> paragraphNewPagePageDiff [
	<gtExample>
	<noTest>
	^self paragraphNewPage pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> rebranding [
	<gtExample>
	<noTest>
	^self diffOf: '08-rebranding'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> rebrandingColourChange [
	<gtExample>
	<noTest>
	^(self category: 'colour changed' of: self rebranding) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> rebrandingDocumentB [
	<gtExample>
	<noTest>
	^self rebranding documentB
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> rebrandingFontChange [
	<gtExample>
	<noTest>
	^(self category: 'text style changed' of: self rebranding) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> rebrandingPageDiff [
	<gtExample>
	<noTest>
	^self rebranding pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> resavedCompressed [
	<gtExample>
	<noTest>
	^self diffOf: '10-resaved-compressed'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> resavedCompressedDocumentA [
	<gtExample>
	<noTest>
	^self resavedCompressed documentA
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> resavedCompressedDocumentB [
	<gtExample>
	<noTest>
	^self resavedCompressed documentB
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> signatureReplaced [
	<gtExample>
	<noTest>
	^self diffOf: '01-signature-replaced'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> signatureReplacedPageDiff [
	<gtExample>
	<noTest>
	^self signatureReplaced pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> signatureReplacedTransformChange [
	<gtExample>
	<noTest>
	^(self category: 'transform changed' of: self signatureReplaced) changes
		first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> statementFigures [
	<gtExample>
	<noTest>
	^self diffOf: '05-statement-figures'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> statementFiguresMovedAmount [
	<gtExample>
	<noTest>
	^(self category: 'text moved' of: self statementFigures) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> statementFiguresPageDiff [
	<gtExample>
	<noTest>
	^self statementFigures pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typoFix [
	<gtExample>
	<noTest>
	^self diffOf: '04-typo-fix'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typoFixChangedWord [
	<gtExample>
	<noTest>
	^(self category: 'text changed' of: self typoFix) changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typoFixPageDiff [
	<gtExample>
	<noTest>
	^self typoFix pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typoFixPixelDiff [
	<gtExample>
	<noTest>
	^self typoFix pageDiffs first pixelDiff
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typographicApostrophe [
	<gtExample>
	<noTest>
	^self diffOf: '02-typographic-apostrophe'
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typographicApostropheMovedWord [
	<gtExample>
	<noTest>
	^self typographicApostropheTextMoved changes first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typographicApostrophePageDiff [
	<gtExample>
	<noTest>
	^self typographicApostrophe pageDiffs first
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typographicApostropheTextChanged [
	<gtExample>
	<noTest>
	^self category: 'text changed' of: self typographicApostrophe
]

{ #category : 'examples' }
GtPdfiShowcaseExamples >> typographicApostropheTextMoved [
	<gtExample>
	<noTest>
	^self category: 'text moved' of: self typographicApostrophe
]
