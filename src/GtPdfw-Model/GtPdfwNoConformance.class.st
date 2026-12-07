"
I claim no standard and add nothing. I am the default of every write mode.
"
Class {
	#name : 'GtPdfwNoConformance',
	#superclass : 'GtPdfwConformance',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'writing' }
GtPdfwNoConformance >> addEntriesTo: aCatalog information: anInformation fileWriter: aFileWriter [
	
]

{ #category : 'checking' }
GtPdfwNoConformance >> allowsNestingDepth: anInteger [
	^true
]

{ #category : 'checking' }
GtPdfwNoConformance >> checkMode: aWriteMode [
	
]

{ #category : 'printing' }
GtPdfwNoConformance >> printOn: aStream [
	aStream nextPutAll: 'none'
]
