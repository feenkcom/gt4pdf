"
I turn Lepiter page links into link runs: to the chapter of an exported page, to the public URL of another page, or a gray label.
"
Class {
	#name : 'GtPdfwLepiterLinkResolver',
	#superclass : 'Object',
	#instVars : [
		'destinations',
		'fileNames',
		'publicUrl'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwLepiterLinkResolver class >> entries: aCollectionOfPageEntries publicUrl: aPublicUrlPolicy [
	^self new setEntries: aCollectionOfPageEntries publicUrl: aPublicUrlPolicy
]

{ #category : 'accessing' }
GtPdfwLepiterLinkResolver >> destinationOfPage: aLePage [
	^destinations at: aLePage uid asString
]

{ #category : 'linking' }
GtPdfwLepiterLinkResolver >> grayRun: aLabel style: anInlineStyle in: aBuild [
	"WRITER.md §W11.5: a link that cannot be followed shows its label in gray 0.4"
	aBuild statistics addUnresolvedLink.
	^GtPdfwTextRun string: aLabel
		style: (anInlineStyle withColor: (Color gray: 0.4))
]

{ #category : 'accessing' }
GtPdfwLepiterLinkResolver >> nameOfDatabase: aLeDatabase [
	^aLeDatabase databaseName ifNil: ['']
]

{ #category : 'linking' }
GtPdfwLepiterLinkResolver >> notExportedRunFor: aLePage label: aLabel style: anInlineStyle in: aBuild [
	aBuild addProblem: (GtPdfwPageNotExported
				title: aLePage title
				database: (self nameOfDatabase: aLePage database)
				originSummary: aBuild currentSummary).
	^self grayRun: aLabel style: anInlineStyle in: aBuild
]

{ #category : 'linking' }
GtPdfwLepiterLinkResolver >> runForPage: aLePage label: aLabel style: anInlineStyle in: aBuild [
	| uid |
	uid := aLePage uid asString.
	^destinations
		at: uid
		ifPresent: 
			[:destination |
			aBuild statistics addInternalLink.
			GtPdfwLinkRun runs: 
					{GtPdfwTextRun string: aLabel style: (aBuild style linkOf: anInlineStyle)}
				target: (GtPdfwDestinationTarget name: destination)]
		ifAbsent: 
			[fileNames
				at: uid
				ifPresent: 
					[:fileName |
					aBuild statistics addPublicLink.
					publicUrl
						linkRunTo: fileName
						label: aLabel
						style: (aBuild style linkOf: anInlineStyle)
						ifNone: 
							[self
								notExportedRunFor: aLePage
								label: aLabel
								style: anInlineStyle
								in: aBuild]]
				ifAbsent: 
					[self
						notExportedRunFor: aLePage
						label: aLabel
						style: anInlineStyle
						in: aBuild]]
]

{ #category : 'linking' }
GtPdfwLepiterLinkResolver >> runForTitle: aTitle databaseId: aUuidString label: aLabel style: anInlineStyle in: aBuild [
	"WRITER.md §W11.5: by title, in the database named by db= when given and loaded, else in the snippet's page's database"
	| database |
	database := aUuidString isEmpty
				ifTrue: [aBuild page database]
				ifFalse: 
					[LeDatabasesRegistry defaultLogicalDatabase databaseWithID: aUuidString
						ifNone: 
							[^self
								unresolvedRunForTitle: aTitle
								database: aUuidString
								label: aLabel
								style: anInlineStyle
								in: aBuild]].
	^(database hasPageNamed: aTitle)
		ifTrue: 
			[self
				runForPage: (database pageNamed: aTitle)
				label: aLabel
				style: anInlineStyle
				in: aBuild]
		ifFalse: 
			[self
				unresolvedRunForTitle: aTitle
				database: (self nameOfDatabase: database)
				label: aLabel
				style: anInlineStyle
				in: aBuild]
]

{ #category : 'initialization' }
GtPdfwLepiterLinkResolver >> setEntries: aCollectionOfPageEntries publicUrl: aPublicUrlPolicy [
	publicUrl := aPublicUrlPolicy.
	destinations := Dictionary new.
	aCollectionOfPageEntries
		do: [:each | destinations at: each page uid asString put: each destinationName].
	fileNames := Dictionary new.
	(aPublicUrlPolicy linksToDatabases: (aCollectionOfPageEntries
				collect: [:each | each page database]))
		do: [:each | fileNames at: each page uid asString put: each fileName]
]

{ #category : 'linking' }
GtPdfwLepiterLinkResolver >> unresolvedRunForTitle: aTitle database: aDatabaseName label: aLabel style: anInlineStyle in: aBuild [
	aBuild addProblem: (GtPdfwUnresolvedPageLink
				title: aTitle
				database: aDatabaseName
				originSummary: aBuild currentSummary).
	^self grayRun: aLabel style: anInlineStyle in: aBuild
]
