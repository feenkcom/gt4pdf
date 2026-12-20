Extension { #name : 'LeGitHubWikiExport' }

{ #category : '*GtPdfs-Examples' }
LeGitHubWikiExport class >> gt4pdf [
	"The databases gt4pdf and gt4pdf Spec, written to the clone of the gt4pdf wiki, with code links to the main branch of gt4pdf; previews of lists, tables, trees and texts are written as Markdown, as complete as a page allows but no deeper than the default levels"
	^(self
		databases: (#('gt4pdf' 'gt4pdf Spec')
				collect: [:each | LeDatabasesRegistry defaultLogicalDatabase databaseNamed: each])
		directory: (IceRepository registry
				detect: [:each | each name = 'gt4pdf.wiki']
				ifNone: [self error: 'No Iceberg repository named gt4pdf.wiki'])
					repositoryDirectory asFileReference
		codeRepositories: 
			{LeGitHubWikiCodeRepository
				icebergRepositoryNamed: 'gt4pdf'
				project: 'feenkcom/gt4pdf'
				branch: 'main'})
		exportViewsAsDeclared;
		viewLimits: ((GtPhlowExportLimits new)
					maximumRows: 1000;
					maximumNodes: 2000;
					yourself);
		yourself
]
