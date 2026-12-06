"
I give the chapters of a flow document: their count, titles, levels and destination names, and each chapter newly built when asked.
"
Class {
	#name : 'GtPdfwChapterSource',
	#superclass : 'Object',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'views' }
GtPdfwChapterSource class >> chaptersOf: aChapterSource question: aString on: aView [
	^(aView columnedList)
		title: 'Chapters';
		question: aString;
		priority: 10;
		items: [1 to: aChapterSource size];
		column: 'Index'
			text: [:each | each]
			width: 50;
		column: 'Level'
			text: [:each | aChapterSource levelAt: each]
			width: 50;
		column: 'Title' text: [:each | aChapterSource titleAt: each];
		column: 'Destination'
			text: [:each | GtPdfwDescriptionText quoted: (aChapterSource destinationNameAt: each)]
			width: 160;
		send: [:each | aChapterSource chapterAt: each]
]

{ #category : 'building' }
GtPdfwChapterSource >> addChapterTitled: aString style: aStyle do: aBlock [
	GtPdfwWriterError
		signal: 'The chapters of this document come from ' , self printString
]

{ #category : 'accessing' }
GtPdfwChapterSource >> chapterAt: anIndex [
	"WRITER.md §W8.6: a newly built chapter"
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwChapterSource >> destinationNameAt: anIndex [
	^'chapter-' , anIndex printString
]

{ #category : 'views' }
GtPdfwChapterSource >> gtChaptersFor: aView [
	<gtView>
	^GtPdfwChapterSource
		chaptersOf: self
		question: 'Which chapters, at which levels, with which destinations, does this source give?'
		on: aView
]

{ #category : 'views' }
GtPdfwChapterSource >> gtStyleFor: aView [
	<gtView>
	^(aView textEditor)
		title: 'Style';
		question: 'With which style are these chapters laid out?';
		priority: 20;
		text: 
				['A chapter source has no style of its own: its chapters are laid out with the style of the flow document that uses it (the Style view of the document).'
					asRopedText]
]

{ #category : 'accessing' }
GtPdfwChapterSource >> levelAt: anIndex [
	^1
]

{ #category : 'accessing' }
GtPdfwChapterSource >> newRun [
	"WRITER.md §W8.6: what one command source builds its chapters with; a source that keeps nothing between builds is its own run"
	^self
]

{ #category : 'printing' }
GtPdfwChapterSource >> printOn: aStream [
	aStream
		nextPutAll: self class name;
		nextPutAll: ' of ';
		print: self size;
		nextPutAll: ' chapters'
]

{ #category : 'accessing' }
GtPdfwChapterSource >> problems [
	"WRITER.md §W12: what the source could not build exactly as asked"
	^#()
]

{ #category : 'accessing' }
GtPdfwChapterSource >> size [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwChapterSource >> titleAt: anIndex [
	self subclassResponsibility
]
