"
I am the Metacello baseline of gt4pdf. I load GtPdfi-Model, GtPdfi-Mutool, which requires the model, and GtPdfi-Examples, which requires both; my class-side loadLepiter registers the lepiter-spec and lepiter-gt4pdf directories of the gt4pdf repository in the default Lepiter database and reloads it.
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
				package: 'GtPdfi-Model';
				package: 'GtPdfi-Mutool' with: [spec requires: #('GtPdfi-Model')];
				package: 'GtPdfi-Examples'
					with: [spec requires: #('GtPdfi-Model' 'GtPdfi-Mutool')]]
]
