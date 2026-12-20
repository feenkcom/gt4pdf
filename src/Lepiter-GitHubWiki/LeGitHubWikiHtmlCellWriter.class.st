"
I write a cell as HTML, for the summaries of tree nodes, where GitHub reads no Markdown.
"
Class {
	#name : 'LeGitHubWikiHtmlCellWriter',
	#superclass : 'LeGitHubWikiCellWriter',
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'writing' }
LeGitHubWikiHtmlCellWriter >> emphasized: aString [
	^'<em>' , (self text: aString) , '</em>'
]

{ #category : 'writing' }
LeGitHubWikiHtmlCellWriter >> htmlOfCharacter: aCharacter [
	"A cell stays on one line, and the characters HTML reads as syntax are text"
	aCharacter = $& ifTrue: [^'&amp;'].
	aCharacter = $< ifTrue: [^'&lt;'].
	aCharacter = $> ifTrue: [^'&gt;'].
	^aCharacter isSeparator ifTrue: [' '] ifFalse: [aCharacter asString]
]

{ #category : 'writing' }
LeGitHubWikiHtmlCellWriter >> picture: aRelativePath [
	^'<img src="' , aRelativePath , '">'
]

{ #category : 'writing' }
LeGitHubWikiHtmlCellWriter >> text: aString [
	^String streamContents: 
			[:aStream |
			aString do: [:each | aStream nextPutAll: (self htmlOfCharacter: each)]]
]
