"
I am the code appendix of an export: one entry per class or method referenced, in the order first referenced, and the chapter that shows them.
"
Class {
	#name : 'GtPdfwLepiterCodeAppendix',
	#superclass : 'GtPdfwLepiterAppendix',
	#instVars : [
		'references',
		'referencesByCode'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterCodeAppendix >> chapterWith: aHighlighter [
	"WRITER.md §W11.6: the last chapter, Code references"
	^GtPdfwChapter
		title: GtPdfwLepiterAppendixEntry new title
		level: 1
		destinationName: GtPdfwLepiterAppendixEntry new destinationName
		blocks: (references flatCollect: [:each | each blocksWith: aHighlighter])
		origin: GtPdfwNoOrigin new
]

{ #category : 'accessing' }
GtPdfwLepiterCodeAppendix >> entries [
	^{GtPdfwLepiterAppendixEntry new}
]

{ #category : 'initialization' }
GtPdfwLepiterCodeAppendix >> initialize [
	super initialize.
	references := OrderedCollection new.
	referencesByCode := IdentityDictionary new
]

{ #category : 'linking' }
GtPdfwLepiterCodeAppendix >> linkRun: aRun to: aCodeReference in: aBuild [
	"WRITER.md §W11.6: one entry per distinct class or method, in the order first referenced, under the first name it was referenced by"
	| reference |
	reference := referencesByCode at: aCodeReference referencedCode
				ifAbsentPut: [references add: aCodeReference].
	aBuild statistics addAppendixLink.
	^GtPdfwLinkRun runs: {aRun}
		target: (GtPdfwDestinationTarget name: reference destinationName)
]

{ #category : 'accessing' }
GtPdfwLepiterCodeAppendix >> references [
	^references asArray
]
