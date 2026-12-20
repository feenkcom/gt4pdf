"
I write the Markdown of one wiki page from its Lepiter page, snippet by snippet, and the images of the export resources of the snippets.
"
Class {
	#name : 'LeGitHubWikiPageWriter',
	#superclass : 'Object',
	#traits : 'TLeModelVisitor + TLeExportResourceVisitor',
	#classTraits : 'TLeModelVisitor classTrait + TLeExportResourceVisitor classTrait',
	#instVars : [
		'export',
		'page',
		'stream'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiPageWriter class >> export: anExport page: aWikiPage stream: aStream [
	^self new setExport: anExport page: aWikiPage stream: aStream
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> codeBlockOf: aString language: aLanguage [
	"The fence is longer than any run of backquotes in the code"
	| fence |
	fence := '```'.
	[aString includesSubstring: fence] whileTrue: [fence := fence , '`'].
	^fence , aLanguage , String lf , aString withUnixLineEndings , String lf
		, fence
]

{ #category : 'accessing' }
LeGitHubWikiPageWriter >> context [
	^export context
]

{ #category : 'accessing' }
LeGitHubWikiPageWriter >> export [
	^export
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> imageOf: anExportResource alternativeText: aString [
	"Only the resources a page shows are rendered: the first writing requires them"
	| image |
	anExportResource beRequiredResource.
	image := page addImageOf: anExportResource.
	image isRendered
		ifFalse: 
			[page
				addProblem: 'Not rendered (' , anExportResource state label asString
						, '): ' , aString].
	^image isRendered
		ifTrue: 
			['![' , (LeGitHubWikiExport escapedLabel: aString) , ']('
				, image relativePath , ')']
		ifFalse: 
			['*(' , (LeGitHubWikiExport escapedLabel: aString) , ': not rendered)*']
]

{ #category : 'private' }
LeGitHubWikiPageWriter >> labelOf: anExampleAnnotationResource [
	"An example that cannot run has no label, and a failed one answers the print string of its error"
	| label |
	label := anExampleAnnotationResource computedLabel.
	(label isNil or: [anExampleAnnotationResource example isSuccess not])
		ifTrue: 
			[page addProblem: 'Example failed: '
						, anExampleAnnotationResource annotation source].
	^LeGitHubWikiExport
		escapedLabel: (label ifNil: [anExampleAnnotationResource annotation source])
				asString
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> markdownOf: anExportResource [
	^anExportResource acceptVisitor: self
]

{ #category : 'accessing' }
LeGitHubWikiPageWriter >> page [
	^page
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> previewOf: anExampleResource alternativeText: aString [
	| exportedView markdown |
	exportedView := export exportedViewOf: anExampleResource.
	markdown := exportedView acceptVisitor: (LeGitHubWikiViewWriter
						pageWriter: self
						resource: anExampleResource
						alternativeText: aString).
	page addPreview: (LeGitHubWikiPreview
				name: aString
				exportedView: exportedView
				markdown: markdown).
	^markdown
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> resourcesOf: aSource [
	^self context resources select: [:each | each source == aSource]
]

{ #category : 'initialization' }
LeGitHubWikiPageWriter >> setExport: anExport page: aWikiPage stream: aStream [
	export := anExport.
	page := aWikiPage.
	stream := aStream
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitElementSnippet: aSnippet [
	"An element snippet is shown by the picture of its element, not by its code"
	^self visitSnippet: aSnippet
]

{ #category : 'visiting resources' }
LeGitHubWikiPageWriter >> visitExportExampleSnippetResource: anExportResource [
	| name blocks |
	name := anExportResource snippet exampleBehaviorName , '>>#'
				, anExportResource snippet exampleSelector.
	blocks := OrderedCollection new.
	anExportResource wantsCodeOutput
		ifTrue: 
			[blocks
				add: (self codeBlockOf: anExportResource sourceCode language: 'smalltalk')].
	anExportResource wantsPreviewOutput
		ifTrue: [blocks add: (self previewOf: anExportResource alternativeText: name)].
	blocks ifEmpty: [page addProblem: 'Example not shown: ' , name].
	^String lf , String lf join: blocks
]

{ #category : 'visiting resources' }
LeGitHubWikiPageWriter >> visitExportExternalImageSnippetResource: anExportResource [
	^'![](<' , anExportResource imgSrc , '>)'
]

{ #category : 'visiting resources' }
LeGitHubWikiPageWriter >> visitExportSnippetResource: anExportResource [
	^self imageOf: anExportResource
		alternativeText: anExportResource source class name
]

{ #category : 'visiting resources' }
LeGitHubWikiPageWriter >> visitExportTextSnippetExampleAnnotationResource: anExportResource [
	"An example annotation with a label shows the label it computes, without one the preview of the example"
	^anExportResource wantsLabelOutput
		ifTrue: [self labelOf: anExportResource]
		ifFalse: 
			[String lf , (self previewOf: anExportResource
						alternativeText: anExportResource annotation source)
				, String lf]
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitJavaScriptSnippet: aSnippet [
	self writeCode: aSnippet code language: 'javascript'.
	^self visitContent: aSnippet
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitPharoSnippet: aSnippet [
	self writeCode: aSnippet code language: 'smalltalk'.
	^self visitContent: aSnippet
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitPictureSnippet: aSnippet [
	self writeResourcesOf: aSnippet.
	(aSnippet caption ifNil: ['']) ifNotEmpty: 
			[:caption |
			self writeBlock: '*' , (LeGitHubWikiExport escapedLabel: caption) , '*'].
	^self visitContent: aSnippet
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitPythonSnippet: aSnippet [
	self writeCode: aSnippet code language: 'python'.
	^self visitContent: aSnippet
]

{ #category : 'visiting resources' }
LeGitHubWikiPageWriter >> visitResource: anExportResource [
	page addProblem: 'Not exported: ' , anExportResource class name.
	^''
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitSnippet: aSnippet [
	"Examples, elements and other snippets are shown by the images the export renders of them"
	self writeResourcesOf: aSnippet.
	^self visitContent: aSnippet
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitTextSnippet: aSnippet [
	self
		writeBlock: (LeGitHubWikiTextWriter pageWriter: self snippet: aSnippet)
				markdown.
	^self visitContent: aSnippet
]

{ #category : 'visiting' }
LeGitHubWikiPageWriter >> visitTextualSnippet: aSnippet [
	"Other code snippets, such as shell scripts, keep their code without a language"
	self writeCode: aSnippet contentAsString language: ''.
	^self visitContent: aSnippet
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> writeBlock: aString [
	aString isEmpty ifTrue: [^self].
	stream
		nextPutAll: aString withUnixLineEndings;
		lf;
		lf
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> writeCode: aString language: aLanguage [
	self writeBlock: (self codeBlockOf: aString language: aLanguage)
]

{ #category : 'writing' }
LeGitHubWikiPageWriter >> writeResourcesOf: aSnippet [
	(self resourcesOf: aSnippet)
		ifEmpty: [page addProblem: 'Not exported: ' , aSnippet class name]
		ifNotEmpty: [:resources | resources do: [:each | self writeBlock: (self markdownOf: each)]]
]
