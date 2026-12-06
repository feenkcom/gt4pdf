"
I build the inline runs of a paragraph, heading, caption or placeholder from a base inline style.
"
Class {
	#name : 'GtPdfwParagraphBuilder',
	#superclass : 'Object',
	#instVars : [
		'style',
		'chapterSource',
		'baseStyle',
		'runs'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwParagraphBuilder class >> style: aStyle chapterSource: aChapterSource base: anInlineStyle [
	^self new setStyle: aStyle chapterSource: aChapterSource base: anInlineStyle
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> add: anInlineRun [
	^runs add: anInlineRun
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> bold: aString [
	self run: aString style: (style boldOf: baseStyle)
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> boldItalic: aString [
	self run: aString style: (style boldItalicOf: baseStyle)
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> code: aString [
	self run: aString style: (style inlineCodeOf: baseStyle)
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> italic: aString [
	self run: aString style: (style italicOf: baseStyle)
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> link: aLinkTarget do: aBlock [
	"WRITER.md §W8.2: a link around the runs built in aBlock, in the link colour"
	| inner |
	inner := GtPdfwParagraphBuilder
				style: style
				chapterSource: chapterSource
				base: (style linkOf: baseStyle).
	aBlock value: inner.
	runs add: (GtPdfwLinkRun runs: inner runs target: aLinkTarget)
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> link: aString toChapter: anIndex [
	self link: aString
		toDestination: (chapterSource destinationNameAt: anIndex)
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> link: aString toDestination: aName [
	self link: (GtPdfwDestinationTarget name: aName)
		do: [:paragraph | paragraph text: aString]
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> link: aString toUri: aUri [
	self link: (GtPdfwUriTarget uri: aUri)
		do: [:paragraph | paragraph text: aString]
]

{ #category : 'printing' }
GtPdfwParagraphBuilder >> printOn: aStream [
	aStream
		nextPutAll: 'paragraph builder, ';
		print: runs size;
		nextPutAll: ' runs'
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> run: aString style: anInlineStyle [
	runs add: (GtPdfwTextRun string: aString style: anInlineStyle)
]

{ #category : 'accessing' }
GtPdfwParagraphBuilder >> runs [
	^runs asArray
]

{ #category : 'initialization' }
GtPdfwParagraphBuilder >> setStyle: aStyle chapterSource: aChapterSource base: anInlineStyle [
	style := aStyle.
	chapterSource := aChapterSource.
	baseStyle := anInlineStyle.
	runs := OrderedCollection new
]

{ #category : 'building' }
GtPdfwParagraphBuilder >> text: aString [
	self run: aString style: baseStyle
]
