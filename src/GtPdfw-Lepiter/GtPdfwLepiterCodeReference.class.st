"
I am one reference of the code appendix: a class or method that an annotation names, with its destination.
"
Class {
	#name : 'GtPdfwLepiterCodeReference',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'building' }
GtPdfwLepiterCodeReference >> blocksWith: aHighlighter [
	^
	{GtPdfwAnchorBlock name: self destinationName.
	GtPdfwHeadingBlock level: 2
		runs: 
			{GtPdfwTextRun string: name
				style: (aHighlighter style headingStyleOfLevel: 2)}}
			, (self codeBlocksWith: aHighlighter)
]

{ #category : 'building' }
GtPdfwLepiterCodeReference >> codeBlocksWith: aHighlighter [
	self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfwLepiterCodeReference >> destinationName [
	"WRITER.md §W11.6: code/<Class>>selector> or code/<Class>"
	^'code/' , name
]

{ #category : 'building' }
GtPdfwLepiterCodeReference >> ifLinked: aBlock [
	^aBlock value: self
]

{ #category : 'building' }
GtPdfwLepiterCodeReference >> linkRun: aRun in: aLepiterBuild [
	^aLepiterBuild appendix linkRun: aRun to: self in: aLepiterBuild
]

{ #category : 'accessing' }
GtPdfwLepiterCodeReference >> name [
	^name
]

{ #category : 'printing' }
GtPdfwLepiterCodeReference >> printOn: aStream [
	aStream
		nextPutAll: 'code reference ';
		nextPutAll: name
]

{ #category : 'accessing' }
GtPdfwLepiterCodeReference >> referencedCode [
	"The class or the CompiledMethod: two names of one inherited method are one entry"
	^self subclassResponsibility
]
