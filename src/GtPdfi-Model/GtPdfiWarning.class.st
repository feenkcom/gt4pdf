"
I am the warning severity of a finding: named warning, shown in orange, rank 2.
"
Class {
	#name : 'GtPdfiWarning',
	#superclass : 'GtPdfiSeverity',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiWarning >> color [
	^Color orange
]

{ #category : 'accessing' }
GtPdfiWarning >> name [
	^'warning'
]
