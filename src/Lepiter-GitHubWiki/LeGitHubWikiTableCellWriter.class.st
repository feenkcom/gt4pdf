"
I write a cell of a tree table as HTML, with break opportunities in long words, so that no word widens its cell.
"
Class {
	#name : 'LeGitHubWikiTableCellWriter',
	#superclass : 'LeGitHubWikiHtmlCellWriter',
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'breaking' }
LeGitHubWikiTableCellWriter class >> breakOpportunity [
	"GitHub removes wbr elements, but keeps a zero-width space"
	^Character value: 16r200B
]

{ #category : 'breaking' }
LeGitHubWikiTableCellWriter class >> breakRun [
	^16
]

{ #category : 'breaking' }
LeGitHubWikiTableCellWriter class >> breakable: aString [
	"A word longer than the break run may break, so that no word widens its cell; shorter words stay whole, so that they are found as they are"
	^String streamContents: 
			[:aStream |
			| word |
			word := WriteStream on: String new.
			aString do: 
					[:each |
					each isSeparator
						ifTrue: 
							[aStream
								nextPutAll: (self breakableWord: word contents);
								nextPut: each.
							word resetContents]
						ifFalse: [word nextPut: each]].
			aStream nextPutAll: (self breakableWord: word contents)]
]

{ #category : 'breaking' }
LeGitHubWikiTableCellWriter class >> breakableWord: aString [
	"It may break before a / inside it, between a lower-case and an upper-case letter, and after a break run without a break"
	aString size <= self breakRun ifTrue: [^aString].
	^String streamContents: 
			[:aStream |
			| run |
			run := 0.
			aString doWithIndex: 
					[:each :index |
					aStream nextPut: each.
					run := run + 1.
					(index < aString size and: 
							[| following |
							following := aString at: index + 1.
							following = $/ or: 
									[(each isLowercase and: [following isUppercase]) or: [run >= self breakRun]]])
						ifTrue: 
							[aStream nextPut: self breakOpportunity.
							run := 0]]]
]

{ #category : 'writing' }
LeGitHubWikiTableCellWriter >> htmlOfCharacter: aCharacter [
	"A break opportunity is written as an entity, so that the Markdown shows where it is"
	^aCharacter = self class breakOpportunity
		ifTrue: ['&#8203;']
		ifFalse: [super htmlOfCharacter: aCharacter]
]

{ #category : 'writing' }
LeGitHubWikiTableCellWriter >> text: aString [
	^super text: (self class breakable: aString)
]
