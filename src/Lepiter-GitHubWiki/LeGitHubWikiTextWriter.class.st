"
I write the Markdown of a Lepiter text snippet: I keep its source and replace its annotations, page links and image links.
"
Class {
	#name : 'LeGitHubWikiTextWriter',
	#superclass : 'LeExportTextSnippetVisitor',
	#instVars : [
		'pageWriter',
		'replacements'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiTextWriter class >> pageWriter: aPageWriter snippet: aTextSnippet [
	^self new setPageWriter: aPageWriter snippet: aTextSnippet
]

{ #category : 'visiting' }
LeGitHubWikiTextWriter >> acceptNode: aNode [
	"Every node is written by me, not by the component visitors that collect export resources"
	aNode ifNil: [^nil].
	^aNode acceptVisitor: self
]

{ #category : 'links' }
LeGitHubWikiTextWriter >> linkToTitle: aTitle label: aLabel [
	^pageWriter export
		pageTitled: aTitle
		from: pageWriter page
		ifFound: [:wikiPage | pageWriter export linkTo: wikiPage label: aLabel]
		ifNone: 
			[pageWriter page addProblem: 'No page titled: ' , aTitle.
			LeGitHubWikiExport escapedLabel: aLabel]
]

{ #category : 'writing' }
LeGitHubWikiTextWriter >> markdown [
	"Lepiter text is written in Markdown: the source is kept, and only annotations, page links, image links and markup characters in plain text are replaced; a replaced node replaces the nodes inside it"
	| source position |
	replacements removeAll.
	snippet ast acceptVisitor: self.
	source := snippet string.
	position := 1.
	^String streamContents: 
			[:aStream |
			(replacements asSortedCollection: 
					[:a :b |
					a first < b first or: [a first = b first and: [a second >= b second]]])
				do: 
					[:each |
					each first >= position
						ifTrue: 
							[aStream
								nextPutAll: (source copyFrom: position to: each first - 1);
								nextPutAll: each third.
							position := each second + 1]].
			aStream nextPutAll: (source copyFrom: position to: source size)]
]

{ #category : 'accessing' }
LeGitHubWikiTextWriter >> pageWriter [
	^pageWriter
]

{ #category : 'writing' }
LeGitHubWikiTextWriter >> replace: aNode with: aString [
	replacements add: 
			{aNode startPosition.
			aNode stopPosition.
			aString}
]

{ #category : 'initialization' }
LeGitHubWikiTextWriter >> setPageWriter: aPageWriter snippet: aTextSnippet [
	pageWriter := aPageWriter.
	replacements := OrderedCollection new.
	self
		context: aPageWriter context;
		snippet: aTextSnippet
]

{ #category : 'visiting' }
LeGitHubWikiTextWriter >> visitDocumenterAnnotation: aNode [
	aNode annotation
		ifNil: 
			[pageWriter page addProblem: 'Unparsed annotation: ' , aNode source.
			self replace: aNode with: (pageWriter export codeOf: aNode source)]
		ifNotNil: 
			[:annotation |
			self replace: aNode
				with: (annotation
						acceptVisitor: (LeGitHubWikiAnnotationWriter textWriter: self))].
	^aNode
]

{ #category : 'visiting' }
LeGitHubWikiTextWriter >> visitDoubleBracketLink: aNode [
	self replace: aNode
		with: (self linkToTitle: aNode linkUID label: aNode linkUID).
	^aNode
]

{ #category : 'visiting' }
LeGitHubWikiTextWriter >> visitExternalImageLink: aNode [
	(pageWriter resourcesOf: aNode) ifNotEmpty: 
			[:resources |
			self replace: aNode with: (pageWriter markdownOf: resources first)].
	^aNode
]

{ #category : 'visiting' }
LeGitHubWikiTextWriter >> visitExternalUrlLink: aNode [
	"Lepiter reads any <word> as a link, GitHub only one with a scheme, and drops the others as HTML tags"
	(aNode url includes: $:)
		ifFalse: [self replace: aNode with: '&lt;' , aNode url , '&gt;'].
	^aNode
]

{ #category : 'visiting' }
LeGitHubWikiTextWriter >> visitText: aNode [
	(aNode source includes: $<)
		ifTrue: 
			[self replace: aNode
				with: (LeGitHubWikiExport escapedText: aNode source
						followedBy: (snippet string copyFrom: aNode stopPosition + 1
								to: (aNode stopPosition + 1 min: snippet string size)))].
	^super visitText: aNode
]
