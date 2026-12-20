"
I answer the text a reader sees in a cell, so that a layout can measure it.
"
Class {
	#name : 'LeGitHubWikiCellText',
	#superclass : 'GtPhlowExportedCellVisitor',
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'visiting' }
LeGitHubWikiCellText >> visitExportedErrorCell: anExportedErrorCell [
	^'error: ' , anExportedErrorCell string
]

{ #category : 'visiting' }
LeGitHubWikiCellText >> visitExportedPictureCell: anExportedPictureCell [
	"A picture has no text to measure"
	^''
]

{ #category : 'visiting' }
LeGitHubWikiCellText >> visitExportedTextCell: anExportedTextCell [
	^anExportedTextCell string
]
