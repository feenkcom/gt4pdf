"
I am the error severity of a finding (a severity, not an exception): named error, shown in red, rank 1.
"
Class {
	#name : 'GtPdfiError',
	#superclass : 'GtPdfiSeverity',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiError >> color [
	^Color red
]

{ #category : 'accessing' }
GtPdfiError >> name [
	^'error'
]
