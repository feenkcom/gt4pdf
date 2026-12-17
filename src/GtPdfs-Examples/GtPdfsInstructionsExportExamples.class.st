"
I show the export of the spec instructions: the files of the repository are those a fresh export builds, and a file that differs is named with its first differing line.
"
Class {
	#name : 'GtPdfsInstructionsExportExamples',
	#superclass : 'Object',
	#category : 'GtPdfs-Examples',
	#package : 'GtPdfs-Examples'
}

{ #category : 'examples' }
GtPdfsInstructionsExportExamples >> finalLineBreakDifferenceIsDescribed [
	"In a folder in memory: a file that lacks the final line break of the export, or has one more, says so instead of naming a line"
	<gtExample>
	| folder export text descriptions |
	folder := FileSystem memory root.
	export := GtPdfsInstructionsExport
				database: GtPdfsInstructionsExport specDatabase
				folder: folder.
	text := export texts at: 'COMMON.md'.
	self assert: (text endsWith: String lf).
	folder / 'COMMON.md'
		writeStreamDo: [:stream | stream nextPutAll: text allButLast].
	folder / 'INSTRUCTIONS.md' writeStreamDo: 
			[:stream |
			stream nextPutAll: (export texts at: 'INSTRUCTIONS.md') , String lf].
	descriptions := export outdatedFileDescriptions.
	self assert: descriptions first
		equals: 'COMMON.md: only the line breaks at the end differ: the file ends with 0, the export with 1'.
	self assert: descriptions second
		equals: 'INSTRUCTIONS.md: only the line breaks at the end differ: the file ends with 2, the export with 1'.
	^descriptions
]

{ #category : 'examples' }
GtPdfsInstructionsExportExamples >> outdatedFileIsDescribed [
	"In a folder in memory: a file that differs from the export is named with its first differing line, a missing file as missing"
	<gtExample>
	| folder export text descriptions |
	folder := FileSystem memory root.
	export := GtPdfsInstructionsExport
				database: GtPdfsInstructionsExport specDatabase
				folder: folder.
	text := export texts at: 'COMMON.md'.
	folder / 'COMMON.md'
		writeStreamDo: [:stream | stream nextPutAll: (text copyReplaceAll: '## ' with: '### ')].
	descriptions := export outdatedFileDescriptions.
	self assert: descriptions size equals: 3.
	self assert: (descriptions first beginsWith: 'COMMON.md, line ').
	self assert: (descriptions first includesSubstring: '### ').
	self assert: descriptions second
		equals: 'INSTRUCTIONS.md: the file is missing'.
	self assert: export writeOutdatedFiles asArray
		equals: #('COMMON.md' 'INSTRUCTIONS.md' 'WRITER.md').
	self assert: export outdatedFileDescriptions isEmpty.
	^descriptions
]

{ #category : 'examples' }
GtPdfsInstructionsExportExamples >> specFilesAreUpToDate [
	"The files COMMON.md, INSTRUCTIONS.md and WRITER.md of the folder spec are a fresh export of the pages of the database gt4pdf Spec; after a page changes, export them with the page Export the instructions"
	<gtExample>
	| export outdated |
	export := GtPdfsInstructionsExport gt4pdf.
	outdated := export outdatedFileDescriptions.
	self assert: outdated isEmpty description: [String cr join: outdated].
	^export
]
