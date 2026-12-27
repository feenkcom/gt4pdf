"
I am the Lepiter model visitor of the export: I add to TLeModelVisitor the visit methods of the snippets it lacks (the GitHub snippets), ending in visitSnippet:, so that my subclasses can visit every snippet of a page (WRITER.md §W11.4).
"
Class {
	#name : 'GtPdfwLepiterModelVisitor',
	#superclass : 'Object',
	#traits : 'TLeModelVisitor',
	#classTraits : 'TLeModelVisitor classTrait',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'visiting' }
GtPdfwLepiterModelVisitor >> visit: aLeContent [
	^aLeContent acceptVisitor: self
]

{ #category : 'visiting' }
GtPdfwLepiterModelVisitor >> visitGitHubIssueSnippet: aLeSnippet [
	"Not in TLeModelVisitor; the last row of the mapping"
	self visitSnippet: aLeSnippet
]

{ #category : 'visiting' }
GtPdfwLepiterModelVisitor >> visitGitHubSnippet: aLeSnippet [
	"Not in TLeModelVisitor; the last row of the mapping"
	self visitSnippet: aLeSnippet
]

{ #category : 'visiting' }
GtPdfwLepiterModelVisitor >> visitGitHubTagSnippet: aLeSnippet [
	"Not in TLeModelVisitor; the last row of the mapping"
	self visitSnippet: aLeSnippet
]
