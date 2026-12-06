"
I place the title of a chapter, with the chapter's destination and outline item.
"
Class {
	#name : 'GtPdfwTitleUnit',
	#superclass : 'GtPdfwHeadingUnit',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'placing' }
GtPdfwTitleUnit >> addNavigationTo: aCollection top: aTop in: aLayout origin: anOrigin [
	"WRITER.md §W8.4, §W8.7: the chapter's destination at the top of the frame of its first page; an outline item of the chapter's level"
	aCollection
		add: ((GtPdfwDestinationCommand name: aLayout chapterDestination
					top: aLayout pageHeight - aTop) withOrigin: anOrigin);
		add: ((GtPdfwOutlineCommand
					title: aLayout chapterTitle
					level: aLayout chapterLevel
					destination: aLayout chapterDestination) withOrigin: anOrigin)
]
