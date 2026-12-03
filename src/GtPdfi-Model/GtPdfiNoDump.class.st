"
I am the dump of a document without a backend layer, answered by GtPdfiNoBackend and by GtPdfiMutoolRunner when mutool fails or its dump is rejected; I add the failure messages to the document as findings. I am not present: the document takes its object table and trailer from the scan and gets one page per page tree object, each with a GtPdfiNoPageDump.
"
Class {
	#name : 'GtPdfiNoDump',
	#superclass : 'Object',
	#instVars : [
		'failureMessages'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiNoDump class >> failure: aString [
	^self failureMessages: (Array with: aString)
]

{ #category : 'instance creation' }
GtPdfiNoDump class >> failureMessages: aCollection [
	^self new setFailureMessages: aCollection
]

{ #category : 'document' }
GtPdfiNoDump >> addFindingsTo: aDocument [
	failureMessages do: 
			[:each |
			aDocument addFinding: (GtPdfiBackendFailedFinding
						subject: aDocument
						range: GtPdfiNoRange new
						description: each)]
]

{ #category : 'accessing' }
GtPdfiNoDump >> backendDescription [
	^'none'
]

{ #category : 'document' }
GtPdfiNoDump >> effectiveTableFor: aDocument [
	^aDocument scan table
]

{ #category : 'document' }
GtPdfiNoDump >> effectiveTrailerFor: aDocument [
	"§5.5: the trailer of the last revision; /Prev trailers are not merged"
	^aDocument scan lastTrailer
]

{ #category : 'accessing' }
GtPdfiNoDump >> failureMessages [
	^failureMessages
]

{ #category : 'views' }
GtPdfiNoDump >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: (failureMessages ifEmpty: 
					['The document has no backend layer: it was built from the scan only.']
				ifNotEmpty: ['The backend failed: ' , (String cr join: failureMessages)])
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Why does this document have no backend dump?';
		yourself
]

{ #category : 'initialization' }
GtPdfiNoDump >> initialize [
	super initialize.
	failureMessages := #()
]

{ #category : 'testing' }
GtPdfiNoDump >> isPresent [
	^false
]

{ #category : 'accessing' }
GtPdfiNoDump >> pages [
	^#()
]

{ #category : 'document' }
GtPdfiNoDump >> pagesFor: aDocument [
	^aDocument pageTreeObjects withIndexCollect: 
			[:each :index |
			GtPdfiPage
				document: aDocument
				number: index
				object: each
				pageDump: GtPdfiNoPageDump new]
]

{ #category : 'accessing' }
GtPdfiNoDump >> pdfVersion [
	^GtPdfiNoVersion new
]

{ #category : 'printing' }
GtPdfiNoDump >> printOn: aStream [
	aStream nextPutAll: 'no dump'.
	failureMessages do: 
			[:each |
			aStream
				nextPutAll: ' (';
				nextPutAll: each;
				nextPut: $)]
]

{ #category : 'accessing' }
GtPdfiNoDump >> repaired [
	^false
]

{ #category : 'accessing' }
GtPdfiNoDump >> runRecord [
	^GtPdfiNoRunRecord new
]

{ #category : 'initialization' }
GtPdfiNoDump >> setFailureMessages: aCollection [
	failureMessages := aCollection asArray
]
