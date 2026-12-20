"
I am the Metacello baseline of gt4pdf. I load the reader (GtPdfi-Model, GtPdfi-Mutool, GtPdfi-Examples), the writer (GtPdfw-Model, GtPdfw-Bloc, GtPdfw-Lepiter, GtPdfw-Tools, GtPdfw-Examples) and the specification support (GtPdfs-Model, which reads the reader and writer models, and GtPdfs-Examples, which runs the examples of both); my class-side loadLepiter registers the lepiter-spec and lepiter-gt4pdf directories of the gt4pdf repository in the default Lepiter database and reloads it.
"
Class {
	#name : 'BaselineOfGt4PDF',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfGt4PDF',
	#package : 'BaselineOfGt4PDF'
}

{ #category : 'loading' }
BaselineOfGt4PDF class >> loadLepiter [
	IceRepository registry
		detect: [:aRepository | aRepository name = 'gt4pdf']
		ifFound: 
			[:aRepository |
			| defaultDatabase currentProperties |
			defaultDatabase := LeDatabasesRegistry defaultLogicalDatabase.
			currentProperties := defaultDatabase properties.
			#('lepiter-spec' 'lepiter-gt4pdf') do: 
					[:aDirectoryName |
					currentProperties
						addRegisteredUrl: (aRepository repositoryDirectory / aDirectoryName)
								asLepiterZnUrl].
			defaultDatabase reload]
		ifNone: [self inform: 'Repository not found.']
]

{ #category : 'baseline' }
BaselineOfGt4PDF >> baseline: spec [
	<baseline>
	^spec for: #common
		do: 
			[spec
				package: 'GToolkit-Phlow-Export';
				package: 'GToolkit-Phlow-Export-Examples'
					with: [spec requires: #('GToolkit-Phlow-Export')];
				package: 'GtPdfi-Model' with: [spec requires: #('GToolkit-Phlow-Export')];
				package: 'GtPdfi-Mutool' with: [spec requires: #('GtPdfi-Model')];
				package: 'GtPdfi-Examples'
					with: [spec requires: #('GtPdfi-Model' 'GtPdfi-Mutool')];
				package: 'GtPdfw-Model';
				package: 'GtPdfw-Bloc' with: [spec requires: #('GtPdfw-Model')];
				package: 'GtPdfw-Lepiter'
					with: [spec requires: #('GtPdfw-Model' 'GtPdfw-Bloc')];
				package: 'GtPdfw-Tools'
					with: [spec requires: #('GtPdfw-Model' 'GtPdfi-Model' 'GtPdfi-Mutool')];
				package: 'GtPdfw-Examples'
					with: 
						[spec
							requires: #('GtPdfw-Model' 'GtPdfw-Bloc' 'GtPdfw-Lepiter' 'GtPdfw-Tools' 'GtPdfi-Model' 'GtPdfi-Mutool')];
				package: 'GtPdfs-Model'
					with: [spec requires: #('GtPdfi-Model' 'GtPdfi-Mutool' 'GtPdfw-Model')];
				package: 'Lepiter-GitHubWiki'
					with: [spec requires: #('GToolkit-Phlow-Export')];
				package: 'Lepiter-GitHubWiki-Examples'
					with: 
						[spec requires: #('Lepiter-GitHubWiki' 'GToolkit-Phlow-Export-Examples')];
				package: 'GtPdfs-Examples'
					with: 
						[spec
							requires: #('GtPdfs-Model' 'GtPdfi-Examples' 'GtPdfw-Examples' 'Lepiter-GitHubWiki')]]
]
