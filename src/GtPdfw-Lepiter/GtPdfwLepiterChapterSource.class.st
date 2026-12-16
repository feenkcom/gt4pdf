"
I hold the chapters of a Lepiter export: their pages, levels, titles and destinations. I build nothing myself: each build of my chapters is a GtPdfwLepiterChapterRun, which keeps what that build collects (problems, statistics, code references).
"
Class {
	#name : 'GtPdfwLepiterChapterSource',
	#superclass : 'GtPdfwChapterSource',
	#instVars : [
		'export',
		'entries',
		'linkResolver',
		'hasAppendix'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterChapterSource class >> export: aLepiterExport [
	^self new setExport: aLepiterExport
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> chapterAt: anIndex [
	"WRITER.md §W8.6: a newly built chapter, in a run of its own, so that building it for a view or a player changes no later export"
	^self newRun chapterAt: anIndex
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> destinationNameAt: anIndex [
	^(entries at: anIndex) destinationName
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> entries [
	^entries
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> export [
	^export
]

{ #category : 'views' }
GtPdfwLepiterChapterSource >> gtStyleFor: aView [
	<gtView>
	^(aView forward)
		title: 'Style';
		question: 'With which style are these chapters built and laid out?';
		priority: 20;
		object: [export style];
		view: #gtValuesFor:
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> levelAt: anIndex [
	^(entries at: anIndex) level
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> linkResolver [
	^linkResolver
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> newAppendix [
	"WRITER.md §W11.6: the code appendix of one run"
	^hasAppendix
		ifTrue: [GtPdfwLepiterCodeAppendix new]
		ifFalse: [GtPdfwLepiterNoAppendix new]
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> newRun [
	^GtPdfwLepiterChapterRun source: self
]

{ #category : 'initialization' }
GtPdfwLepiterChapterSource >> setExport: aLepiterExport [
	export := aLepiterExport.
	hasAppendix := aLepiterExport hasCodeAppendix.
	entries := aLepiterExport entries , self newAppendix entries.
	linkResolver := GtPdfwLepiterLinkResolver entries: aLepiterExport entries
				publicUrl: aLepiterExport publicUrl
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> size [
	^entries size
]

{ #category : 'accessing' }
GtPdfwLepiterChapterSource >> titleAt: anIndex [
	^(entries at: anIndex) title
]
