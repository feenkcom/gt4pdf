"
I link the classes and methods of the packages of a repository to their Tonel files on GitHub, a method to its line.
"
Class {
	#name : 'LeGitHubWikiCodeRepository',
	#superclass : 'Object',
	#instVars : [
		'project',
		'branch',
		'directory',
		'sourceFolder',
		'packageNames'
	],
	#category : 'Lepiter-GitHubWiki',
	#package : 'Lepiter-GitHubWiki'
}

{ #category : 'instance creation' }
LeGitHubWikiCodeRepository class >> icebergRepositoryNamed: aName project: aString branch: aBranchString [
	"The clone known to Iceberg gives the folder of the files, their source folder and the packages"
	| repository |
	repository := IceRepository registry detect: [:each | each name = aName]
				ifNone: [self error: 'No Iceberg repository named ' , aName].
	^self
		project: aString
		branch: aBranchString
		directory: repository repositoryDirectory asFileReference
		sourceFolder: repository subdirectory
		packageNames: (repository workingCopy packages collect: [:each | each name])
]

{ #category : 'instance creation' }
LeGitHubWikiCodeRepository class >> project: aString branch: aBranchString directory: aFileReference sourceFolder: aFolderName packageNames: aCollection [
	^self new
		setProject: aString
		branch: aBranchString
		directory: aFileReference
		sourceFolder: aFolderName
		packageNames: aCollection
]

{ #category : 'views' }
LeGitHubWikiCodeRepository >> gtPackagesFor: aView [
	<gtView>
	^(aView list)
		title: 'Packages';
		question: 'Which packages link their classes and methods to this GitHub project?';
		priority: 10;
		items: [packageNames asSortedCollection asArray];
		send: [:each | each asPackage]
]

{ #category : 'testing' }
LeGitHubWikiCodeRepository >> includesClass: aClass [
	^packageNames includes: aClass package name asString
]

{ #category : 'testing' }
LeGitHubWikiCodeRepository >> includesMethod: aMethod [
	^packageNames includes: aMethod package name asString
]

{ #category : 'private' }
LeGitHubWikiCodeRepository >> lineOfMethod: aMethod inFile: aFileReference [
	"Tonel heads a method with its class, >> and its first source line; 0 when the file or the line is not found"
	| header |
	aFileReference exists ifFalse: [^0].
	header := aMethod origin name , ' >> '
				, aMethod sourceCode lines first trimBoth , ' ['.
	^aFileReference contents lines
		detectIndex: [:each | each trimBoth = header]
		ifNone: [0]
]

{ #category : 'private' }
LeGitHubWikiCodeRepository >> pathOfClass: aClass inPackageNamed: aPackageName [
	^sourceFolder , '/' , aPackageName , '/' , aClass name
		, (aClass isTrait ifTrue: ['.trait.st'] ifFalse: ['.class.st'])
]

{ #category : 'private' }
LeGitHubWikiCodeRepository >> pathOfMethod: aMethod [
	"A method of a trait is in the file of the trait, an extension method in the extension file of its package"
	| aClass |
	aClass := aMethod origin instanceSide.
	^aMethod package = aClass package
		ifTrue: 
			[self pathOfClass: aClass inPackageNamed: aClass package name asString]
		ifFalse: 
			[sourceFolder , '/' , aMethod package name asString , '/' , aClass name
				, '.extension.st']
]

{ #category : 'printing' }
LeGitHubWikiCodeRepository >> printOn: aStream [
	aStream
		nextPutAll: project;
		nextPutAll: ' (';
		nextPutAll: branch;
		nextPutAll: ', ';
		print: packageNames size;
		nextPutAll: ' packages)'
]

{ #category : 'accessing' }
LeGitHubWikiCodeRepository >> project [
	^project
]

{ #category : 'initialization' }
LeGitHubWikiCodeRepository >> setProject: aString branch: aBranchString directory: aFileReference sourceFolder: aFolderName packageNames: aCollection [
	project := aString.
	branch := aBranchString.
	directory := aFileReference.
	sourceFolder := aFolderName.
	packageNames := (aCollection collect: [:each | each asString]) asSet
]

{ #category : 'links' }
LeGitHubWikiCodeRepository >> urlOfClass: aClass [
	^self urlOfFile: (self pathOfClass: aClass
				inPackageNamed: aClass package name asString)
]

{ #category : 'private' }
LeGitHubWikiCodeRepository >> urlOfFile: aPath [
	^'https://github.com/' , project , '/blob/' , branch , '/' , aPath
]

{ #category : 'links' }
LeGitHubWikiCodeRepository >> urlOfMethod: aMethod [
	"A method opens at its line in the Tonel file of its class, or of its extensions in another package"
	| path line |
	path := self pathOfMethod: aMethod.
	line := self lineOfMethod: aMethod inFile: directory / path.
	^(self urlOfFile: path)
		, (line > 0 ifTrue: ['#L' , line printString] ifFalse: [''])
]
