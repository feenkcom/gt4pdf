"
I am an absent font: one a Tf or a gs /Font names that is not in the resources or not a font dictionary of the object table, the font of the initial graphics state, or the parent of a CIDFont that no Type0 font refers to. I read codes one byte each and have no text map and no widths, so text positions become approximate; I report the unresolved font to the interpreter.
"
Class {
	#name : 'GtPdfiMissingFont',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiMissingFont class >> name: aName [
	^self new setName: aName
]

{ #category : 'findings' }
GtPdfiMissingFont >> addFindingsTo: aDocument [
]

{ #category : 'querying' }
GtPdfiMissingFont >> addUsedObjectsTo: aSet [
]

{ #category : 'accessing' }
GtPdfiMissingFont >> baseFont [
	^''
]

{ #category : 'content' }
GtPdfiMissingFont >> codespace [
	"INSTRUCTIONS §7.3: a missing font is read as a simple font"
	^GtPdfiCodespace oneByte
]

{ #category : 'accessing' }
GtPdfiMissingFont >> descendantFonts [
	^#()
]

{ #category : 'accessing' }
GtPdfiMissingFont >> encoding [
	^''
]

{ #category : 'views' }
GtPdfiMissingFont >> gtDescriptionFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'Font ' , name
				, ' is not a font dictionary of the object table.'
		on: aView
		title: 'Description'
		priority: 10)
		question: 'Why is this font missing?';
		yourself
]

{ #category : 'views' }
GtPdfiMissingFont >> gtSummaryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'Font ' , name
				, ' is missing: it is not a font dictionary of the object table (or no Tf selected a font), so its codes are read one byte each and its widths are unknown.'
		on: aView
		title: 'Summary'
		priority: 10)
		question: 'Why is this font missing and how are its codes read?';
		yourself
]

{ #category : 'testing' }
GtPdfiMissingFont >> isEmbedded [
	^false
]

{ #category : 'testing' }
GtPdfiMissingFont >> isMissing [
	^true
]

{ #category : 'accessing' }
GtPdfiMissingFont >> name [
	^name
]

{ #category : 'accessing' }
GtPdfiMissingFont >> object [
	^GtPdfiMissingObject number: 0
]

{ #category : 'accessing' }
GtPdfiMissingFont >> parentDescription [
	^''
]

{ #category : 'printing' }
GtPdfiMissingFont >> printOn: aStream [
	aStream
		nextPutAll: 'missing font ';
		nextPutAll: name
]

{ #category : 'content' }
GtPdfiMissingFont >> reportUnresolvedFor: anOperation to: anInterpreter [
	anInterpreter reportUnresolvedFont: self for: anOperation
]

{ #category : 'initialization' }
GtPdfiMissingFont >> setName: aName [
	name := aName
]

{ #category : 'accessing' }
GtPdfiMissingFont >> subtype [
	^''
]

{ #category : 'accessing' }
GtPdfiMissingFont >> textMap [
	^GtPdfiNoTextMap new
]

{ #category : 'content' }
GtPdfiMissingFont >> textSpaceWidthOf: aCode ifUnknown: aBlock [
	^aBlock value
]

{ #category : 'querying' }
GtPdfiMissingFont >> usingPages [
	^#()
]
