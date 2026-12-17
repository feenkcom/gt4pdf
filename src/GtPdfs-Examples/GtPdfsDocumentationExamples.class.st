"
I am the examples that check the gt4pdf documentation: annotations and example snippets resolve to code, page links to pages.
"
Class {
	#name : 'GtPdfsDocumentationExamples',
	#superclass : 'Object',
	#category : 'GtPdfs-Examples',
	#package : 'GtPdfs-Examples'
}

{ #category : 'examples' }
GtPdfsDocumentationExamples >> brokenPageLinkIsFound [
	"The check finds a link to a page that its database does not have, and accepts a link to one it has"
	<gtExample>
	| database target source |
	database := LeDatabase new.
	target := LePage named: 'A linked page'.
	source := LePage named: 'A page with links'.
	database
		addPage: target;
		addPage: source.
	source addSnippet: (LeTextSnippet
				string: 'See [[A linked page]] and [[A page that does not exist]].').
	self
		assert: ((self brokenPageLinksIn: source)
				collect: [:each | each targetPageTitle]) asArray
		equals: #('A page that does not exist').
	^source
]

{ #category : 'checking' }
GtPdfsDocumentationExamples >> brokenPageLinksIn: aPage [
	^aPage allOutgoingTextualLinks reject: [:each | each isExistingPage]
]

{ #category : 'accessing' }
GtPdfsDocumentationExamples >> databaseName [
	^'gt4pdf'
]

{ #category : 'examples' }
GtPdfsDocumentationExamples >> documentationResolves [
	"Every code annotation and example snippet of the gt4pdf documentation and of the gt4pdf Spec database resolves to existing code, and every page link to an existing page; both databases must be there with their pages"
	<gtExample>
	| pages broken |
	pages := (self pagesOfDatabaseNamed: self databaseName
				atLeast: self minimumPageCount)
					, (self pagesOfDatabaseNamed: self specDatabaseName
							atLeast: self minimumSpecPageCount).
	broken := pages select: 
					[:each |
					(self hasMissingCodeReferencesIn: each)
						or: [(self brokenPageLinksIn: each) notEmpty]].
	self assert: (broken collect: [:each | each title]) asArray equals: #().
	^pages
]

{ #category : 'checking' }
GtPdfsDocumentationExamples >> hasMissingCodeReferencesIn: aPage [
	"The validator result answers isNotEmpty only"
	^(self missingCodeReferencesIn: aPage) isNotEmpty
]

{ #category : 'accessing' }
GtPdfsDocumentationExamples >> minimumPageCount [
	"The documentation has 48 pages; far fewer means that it is not the documentation that is loaded"
	^45
]

{ #category : 'accessing' }
GtPdfsDocumentationExamples >> minimumSpecPageCount [
	"The spec has 52 pages; far fewer means that it is not the spec that is loaded"
	^45
]

{ #category : 'checking' }
GtPdfsDocumentationExamples >> missingCodeReferencesIn: aPage [
	"The gtClass, gtMethod and gtExample annotations and the example snippets that do not resolve to existing code"
	^LeMissingCodeReferencesModelVisitor new missingReferencesInPage: aPage
]

{ #category : 'examples' }
GtPdfsDocumentationExamples >> missingReferenceIsFound [
	"The check finds an annotation of a class that does not exist"
	<gtExample>
	| page |
	page := LePage named: 'A page with a missing class'.
	page
		addSnippet: (LeTextSnippet string: 'See {{gtClass:GtPdfsNoSuchClass}}.').
	self assert: (self hasMissingCodeReferencesIn: page).
	page := LePage named: 'A page with an existing class'.
	page
		addSnippet: (LeTextSnippet string: 'See {{gtClass:GtPdfsSpecification}}.').
	self assert: (self hasMissingCodeReferencesIn: page) not.
	^page
]

{ #category : 'accessing' }
GtPdfsDocumentationExamples >> pagesOfDatabaseNamed: aString atLeast: anInteger [
	"The pages of the one database of the default logical database with that name, once the repository is registered (see BaselineOfGt4PDF class>>loadLepiter)"
	| databases |
	databases := LeDatabasesRegistry defaultLogicalDatabase databases
				select: [:each | each databaseName = aString].
	self assert: databases size equals: 1.
	self assert: databases first pages size >= anInteger.
	^databases first pages asArray
]

{ #category : 'accessing' }
GtPdfsDocumentationExamples >> specDatabaseName [
	^'gt4pdf Spec'
]
