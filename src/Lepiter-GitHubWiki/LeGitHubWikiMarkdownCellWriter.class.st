"
I write a cell as inline Markdown, for lists and tables.
"
Class {
	#name : 'LeGitHubWikiMarkdownCellWriter',
	#superclass : 'LeGitHubWikiCellWriter',
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'writing' }
LeGitHubWikiMarkdownCellWriter >> emphasized: aString [
	^'*' , (self text: aString) , '*'
]

{ #category : 'writing' }
LeGitHubWikiMarkdownCellWriter >> listMarkerIndexOf: aString [
	"The index of a leading - or +, or of the . or ) after leading digits, when a space or the end follows it and it would start a list; 0 if there is none"
	| index |
	aString ifEmpty: [^0].
	index := ('-+' includes: aString first)
				ifTrue: [1]
				ifFalse: [self orderedListMarkerIndexOf: aString].
	^(index > 0
		and: [index = aString size or: [(aString at: index + 1) isSeparator]])
			ifTrue: [index]
			ifFalse: [0]
]

{ #category : 'writing' }
LeGitHubWikiMarkdownCellWriter >> orderedListMarkerIndexOf: aString [
	| index |
	index := aString findFirst: [:each | each isDigit not].
	^(index > 1 and: ['.)' includes: (aString at: index)])
		ifTrue: [index]
		ifFalse: [0]
]

{ #category : 'writing' }
LeGitHubWikiMarkdownCellWriter >> picture: aRelativePath [
	^'![](' , aRelativePath , ')'
]

{ #category : 'writing' }
LeGitHubWikiMarkdownCellWriter >> text: aString [
	"A cell stays on one line, and the characters Markdown reads as syntax are text"
	| text listMarkerIndex |
	text := aString trimBoth.
	listMarkerIndex := self listMarkerIndexOf: text.
	^String streamContents: 
			[:aStream |
			text doWithIndex: 
					[:each :index |
					(('\`*_[]<>|#&~$' includes: each) or: [index = listMarkerIndex])
						ifTrue: [aStream nextPut: $\].
					aStream
						nextPut: (each isSeparator ifTrue: [Character space] ifFalse: [each])]]
]
