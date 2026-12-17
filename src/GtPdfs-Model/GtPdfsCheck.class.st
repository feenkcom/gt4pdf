"
I am a check of a file that the census can credit: isPassedBy: says whether a record of a file passed me, and the verifies messages say which features I verify, through the feature (isVerifiedBy:). By default I verify nothing; my subclasses name what they verify, and verifiedText says it.
"
Class {
	#name : 'GtPdfsCheck',
	#superclass : 'Object',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'private' }
GtPdfsCheck >> isComparedWithMutool: anOperatorName [
	"The mutool comparison compares the operator names MuPDF reports for the page contents"
	^GtPdfiOperator vocabulary
		at: anOperatorName
		ifPresent: [:operator | operator pdfsIsComparedWithMutool]
		ifAbsent: [false]
]

{ #category : 'private' }
GtPdfsCheck >> isComparedWithMutool: anOperatorName in: aFileRecord [
	"The mutool comparison compares only the page contents, not the forms and appearances they draw"
	^(self isComparedWithMutool: anOperatorName)
		and: [aFileRecord usesOperatorInPageContents: anOperatorName]
]

{ #category : 'private' }
GtPdfsCheck >> isDecodedFilter: aFilterName [
	"A stream GtPdfi cannot decode is a finding; the data of an image filter stays encoded"
	^GtPdfiStreamFilter namedFilterClasses
		anySatisfy: [:each | each filterName = aFilterName and: [each pdfsIsDecoded]]
]

{ #category : 'testing' }
GtPdfsCheck >> isPassedBy: aFileRecord [
	"Whether the check ran on the file during the example and passed"
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfsCheck >> printOn: aStream [
	aStream nextPutAll: self verifiedText
]

{ #category : 'accessing' }
GtPdfsCheck >> verifiedText [
	"What the check verifies, for the views"
	^self subclassResponsibility
]

{ #category : 'testing' }
GtPdfsCheck >> verifiesEntry: anEntryName [
	^false
]

{ #category : 'testing' }
GtPdfsCheck >> verifiesFileStructure [
	^false
]

{ #category : 'testing' }
GtPdfsCheck >> verifiesFilter: aString [
	^false
]

{ #category : 'testing' }
GtPdfsCheck >> verifiesObjectType: aTypeName [
	^false
]

{ #category : 'testing' }
GtPdfsCheck >> verifiesOperator: aString [
	^false
]

{ #category : 'testing' }
GtPdfsCheck >> verifiesOperator: aString in: aFileRecord [
	^self verifiesOperator: aString
]
