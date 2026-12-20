"
I check that every class of Lepiter-GitHubWiki with views has a representative, and that the views of the representatives open.
"
Class {
	#name : 'LeGitHubWikiViewsExamples',
	#superclass : 'Object',
	#category : 'Lepiter-GitHubWiki-Examples',
	#package : 'Lepiter-GitHubWiki-Examples'
}

{ #category : 'accessing' }
LeGitHubWikiViewsExamples >> representatives [
	| export pictures unresolved cells |
	export := LeGitHubWikiExportExamples new export.
	pictures := LeGitHubWikiExportExamples new exampleImage.
	unresolved := LeGitHubWikiExportExamples new unresolvedReferences.
	cells := LeGitHubWikiPreviewExamples new tableWithPictureCells.
	^
	{export.
	export pages first.
	unresolved.
	unresolved pages first.
	pictures pages first images first.
	export codeRepositories first.
	cells pages first previews first.
	cells pages first images first.
	LeGitHubWikiCellImage
		page: cells pages first
		file: FileSystem memory root / 'missing.png'
		fileName: 'missing.png'}
]

{ #category : 'accessing' }
LeGitHubWikiViewsExamples >> viewClasses [
	^('Lepiter-GitHubWiki' asPackage definedClasses
		select: [:each | each methods anySatisfy: [:method | method hasPragmaNamed: #gtView]])
			asSortedCollection: 
				[:a :b |
				LeGitHubWikiExport string: a name precedesOrEquals: b name]
]

{ #category : 'examples' }
LeGitHubWikiViewsExamples >> viewClassesCovered [
	"Every class with views has a representative whose views open"
	<gtExample>
	| representatives |
	representatives := self representatives.
	^self viewClasses asArray collect: 
			[:class |
			self assert: (representatives
						anySatisfy: [:each | each class includesBehavior: class])
				description: [class name , ' has no representative'].
			class
				-> (representatives detect: [:each | each class includesBehavior: class])]
]

{ #category : 'examples' }
LeGitHubWikiViewsExamples >> viewsOpen [
	<gtExample>
	| representatives |
	representatives := self representatives.
	representatives do: [:each | self assertObjectPhlowViewsFor: each].
	^representatives
]
