"
I build the instruction files of the spec (COMMON.md, INSTRUCTIONS.md, WRITER.md) from the pages of a Lepiter database, in the order of the links of their index pages, compare them with the files of a folder (differences, outdatedFileDescriptions) and write the files that differ (writeOutdatedFiles). gt4pdf answers me for the database gt4pdf Spec and the spec folder of the gt4pdf repository.
"
Class {
	#name : 'GtPdfsInstructionsExport',
	#superclass : 'Object',
	#instVars : [
		'database',
		'folder'
	],
	#category : 'GtPdfs-Examples',
	#package : 'GtPdfs-Examples'
}

{ #category : 'instance creation' }
GtPdfsInstructionsExport class >> database: aLeDatabase folder: aFileReference [
	^self new setDatabase: aLeDatabase folder: aFileReference
]

{ #category : 'accessing' }
GtPdfsInstructionsExport class >> generatedNotice [
	^'<!-- Generated from the Lepiter database "gt4pdf Spec" (lepiter-spec/). Edit the pages there and export them with the page "Export the instructions". -->'
]

{ #category : 'instance creation' }
GtPdfsInstructionsExport class >> gt4pdf [
	"The database gt4pdf Spec and the folder spec of the gt4pdf repository"
	^self database: self specDatabase
		folder: ((IceRepository registry detect: [:each | each name = 'gt4pdf']
				ifNone: [self error: 'no Iceberg repository named gt4pdf'])
					repositoryDirectory / 'spec')
				asFileReference
]

{ #category : 'accessing' }
GtPdfsInstructionsExport class >> indexTitles [
	"Each file and the title of the index page it is built from"
	^
	{'COMMON.md' -> 'Common instructions'.
	'INSTRUCTIONS.md' -> 'Instructions'.
	'WRITER.md' -> 'Writer instructions'}
]

{ #category : 'accessing' }
GtPdfsInstructionsExport class >> specDatabase [
	^LeDatabasesRegistry defaultLogicalDatabase databaseNamed: 'gt4pdf Spec'
]

{ #category : 'private' }
GtPdfsInstructionsExport >> differOnlyInFinalLineBreaks: aString and: anotherString [
	^(aString allButLast: (self finalLineBreakCountOf: aString))
		= (anotherString allButLast: (self finalLineBreakCountOf: anotherString))
]

{ #category : 'comparing' }
GtPdfsInstructionsExport >> differenceDescriptionOf: aFileName text: aString [
	| fileText fileLines exportedLines common index |
	(folder / aFileName) exists
		ifFalse: [^aFileName , ': the file is missing'].
	fileText := self fileTextOf: aFileName.
	(self differOnlyInFinalLineBreaks: fileText and: aString)
		ifTrue: 
			[^aFileName
				, ': only the line breaks at the end differ: the file ends with '
					, (self finalLineBreakCountOf: fileText) printString , ', the export with '
				, (self finalLineBreakCountOf: aString) printString].
	fileLines := fileText lines.
	exportedLines := aString lines.
	common := fileLines size min: exportedLines size.
	index := (1 to: common)
				detect: [:each | (fileLines at: each) ~= (exportedLines at: each)]
				ifNone: [common + 1].
	^aFileName , ', line ' , index printString , ': the file has '
		, (self line: index of: fileLines) printString , ', the export has '
		, (self line: index of: exportedLines) printString
]

{ #category : 'comparing' }
GtPdfsInstructionsExport >> differences [
	"File name -> up to date, missing, or the line differences between the file and the export"
	^self texts associations collect: 
			[:each |
			each key -> ((folder / each key) exists
						ifFalse: ['missing']
						ifTrue: 
							[(self isUpToDate: each key text: each value)
								ifTrue: ['up to date']
								ifFalse: 
									[GtDiffBuilder
										computeDifferencesFrom: (self fileTextOf: each key)
										to: each value
										using: GtLineDiffSplitter new]])]
]

{ #category : 'exporting' }
GtPdfsInstructionsExport >> exportOf: aContent [
	"Text snippets as they are, Pharo snippets as pharo code blocks"
	^((GtLLepiterContentExporter new)
		startHeaderLevel: 0;
		strictMode: false;
		content: aContent;
		export) withUnixLineEndings
		trimRight
]

{ #category : 'comparing' }
GtPdfsInstructionsExport >> fileTextOf: aFileName [
	^(folder / aFileName) contents withUnixLineEndings
]

{ #category : 'private' }
GtPdfsInstructionsExport >> finalLineBreakCountOf: aString [
	| count |
	count := 0.
	
	[count < aString size
		and: [(aString at: aString size - count) = Character lf]]
			whileTrue: [count := count + 1].
	^count
]

{ #category : 'accessing' }
GtPdfsInstructionsExport >> folder [
	^folder
]

{ #category : 'comparing' }
GtPdfsInstructionsExport >> isUpToDate: aFileName text: aString [
	^(folder / aFileName) exists and: [(self fileTextOf: aFileName) = aString]
]

{ #category : 'private' }
GtPdfsInstructionsExport >> line: anInteger of: aCollection [
	^anInteger <= aCollection size
		ifTrue: [aCollection at: anInteger]
		ifFalse: ['(no line: the text ends before)']
]

{ #category : 'comparing' }
GtPdfsInstructionsExport >> outdatedFileDescriptions [
	"For each file that is missing or differs from a fresh export: its name and its first differing line"
	^(self texts associations
		reject: [:each | self isUpToDate: each key text: each value])
			collect: [:each | self differenceDescriptionOf: each key text: each value]
]

{ #category : 'printing' }
GtPdfsInstructionsExport >> printOn: aStream [
	aStream
		nextPutAll: 'Export of the instructions to ';
		print: folder
]

{ #category : 'initialization' }
GtPdfsInstructionsExport >> setDatabase: aLeDatabase folder: aFileReference [
	database := aLeDatabase.
	folder := aFileReference
]

{ #category : 'exporting' }
GtPdfsInstructionsExport >> textOfIndexNamed: aString [
	"The first snippet of the index page, then for each page it links to, in the order of the links: a separator, the title of the page and its snippets"
	| index |
	index := database pageNamed: aString.
	^String streamContents: 
			[:stream |
			stream
				nextPutAll: self class generatedNotice;
				lf;
				lf;
				nextPutAll: (self exportOf: index children first).
			index allOutgoingTextualLinks do: 
					[:link |
					| page |
					page := database pageNamed: link targetPageTitle.
					stream
						lf;
						lf;
						nextPutAll: '---';
						lf;
						lf;
						nextPutAll: '## ';
						nextPutAll: page title;
						lf;
						lf;
						nextPutAll: (self exportOf: page)].
			stream lf]
]

{ #category : 'exporting' }
GtPdfsInstructionsExport >> texts [
	"File name -> the text exported from its pages, in the order of the files"
	| texts |
	texts := OrderedDictionary new.
	self class indexTitles
		do: [:each | texts at: each key put: (self textOfIndexNamed: each value)].
	^texts
]

{ #category : 'writing' }
GtPdfsInstructionsExport >> writeOutdatedFiles [
	"Writes the files that are missing or differ from a fresh export, and answers their names"
	^(self texts associations
		reject: [:each | self isUpToDate: each key text: each value]) collect: 
				[:each |
				(folder / each key)
					ensureDelete;
					writeStreamDo: [:stream | stream nextPutAll: each value].
				each key]
]
