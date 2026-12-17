"
I am the record of a file an example wrote: whether the example read it back, and the numbers of the oracle checks that ran on its bytes during the example and passed.
"
Class {
	#name : 'GtPdfsWrittenFileRecord',
	#superclass : 'GtPdfsFileRecord',
	#instVars : [
		'isReadBack',
		'passedChecks'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'instance creation' }
GtPdfsWrittenFileRecord class >> facts: aFileFacts isReadBack: aBoolean passedChecks: aCollection [
	^self new
		setFacts: aFileFacts
		isReadBack: aBoolean
		passedChecks: aCollection
]

{ #category : 'testing' }
GtPdfsWrittenFileRecord >> hasFindings [
	"The findings of the census reading the file without a backend"
	^facts findingCount > 0
]

{ #category : 'testing' }
GtPdfsWrittenFileRecord >> hasPassedCheck: anInteger [
	"Whether the writer oracle ran this check on the bytes of the file during the example, and the check passed"
	^passedChecks includes: anInteger
]

{ #category : 'testing' }
GtPdfsWrittenFileRecord >> isReadBack [
	^isReadBack
]

{ #category : 'initialization' }
GtPdfsWrittenFileRecord >> setFacts: aFileFacts isReadBack: aBoolean passedChecks: aCollection [
	facts := aFileFacts.
	isReadBack := aBoolean.
	passedChecks := aCollection asSet
]
