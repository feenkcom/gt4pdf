"
I am the abstract severity of a finding. My subclasses GtPdfiError, GtPdfiWarning and GtPdfiInfo provide a name, a colour and a rank; severities are equal when they are of the same class.
"
Class {
	#name : 'GtPdfiSeverity',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'comparing' }
GtPdfiSeverity >> = anObject [
	^self class = anObject class
]

{ #category : 'accessing' }
GtPdfiSeverity >> color [
	^self subclassResponsibility
]

{ #category : 'comparing' }
GtPdfiSeverity >> hash [
	^self class hash
]

{ #category : 'accessing' }
GtPdfiSeverity >> name [
	^self subclassResponsibility
]

{ #category : 'printing' }
GtPdfiSeverity >> printOn: aStream [
	aStream nextPutAll: self name
]
