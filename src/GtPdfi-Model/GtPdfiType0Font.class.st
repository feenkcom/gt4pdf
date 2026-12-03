"
I represent a Type0 (composite) font with its descendant GtPdfiCIDFont. My codespace is one two-byte range for a predefined CMap such as Identity-H, or the ranges of an embedded CMap, which also maps codes to CIDs; my widths come from the descendant and my text only from /ToUnicode. Predefined CMaps other than Identity-H/V and embedded CMaps without ranges are reported as unsupported.
"
Class {
	#name : 'GtPdfiType0Font',
	#superclass : 'GtPdfiFont',
	#instVars : [
		'descendant',
		'codespace',
		'cidRanges',
		'unsupportedFeatures'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'findings' }
GtPdfiType0Font >> addFindingsTo: aDocument [
	unsupportedFeatures do: 
			[:each |
			aDocument addFinding: (GtPdfiUnsupportedFeatureFinding
						subject: self
						range: object range
						description: each)]
]

{ #category : 'querying' }
GtPdfiType0Font >> addUsedObjectsTo: aSet [
	super addUsedObjectsTo: aSet.
	descendant addUsedObjectsTo: aSet
]

{ #category : 'content' }
GtPdfiType0Font >> cidOf: aCode [
	| value |
	value := GtPdfiCodespace valueOf: aCode.
	cidRanges do: 
			[:each |
			| low |
			low := GtPdfiCodespace valueOf: (each at: 1).
			((each at: 1) size = aCode size
				and: [value between: low and: (GtPdfiCodespace valueOf: (each at: 2))])
					ifTrue: [^(each at: 3) + value - low]].
	^value
]

{ #category : 'initialization' }
GtPdfiType0Font >> cidRangesIn: anOperationCollection [
	"PDF 32000-1 §9.7.6.1: cidrange entries are <low> <high> cid, cidchar entries <code> cid"
	| result |
	result := OrderedCollection new.
	anOperationCollection do: 
			[:each |
			each name = 'endcidrange'
				ifTrue: 
					[1 to: each operands size - 2
						by: 3
						do: 
							[:index |
							result add: (Array
										with: (each operands at: index) bytes
										with: (each operands at: index + 1) bytes
										with: ((each operands at: index + 2) integerOr: 0))]].
			each name = 'endcidchar'
				ifTrue: 
					[1 to: each operands size - 1
						by: 2
						do: 
							[:index |
							result add: (Array
										with: (each operands at: index) bytes
										with: (each operands at: index) bytes
										with: ((each operands at: index + 1) integerOr: 0))]]].
	^result asArray
]

{ #category : 'content' }
GtPdfiType0Font >> codespace [
	^codespace
]

{ #category : 'accessing' }
GtPdfiType0Font >> descendant [
	^descendant
]

{ #category : 'accessing' }
GtPdfiType0Font >> descendantFonts [
	^Array with: descendant
]

{ #category : 'testing' }
GtPdfiType0Font >> isEmbedded [
	^descendant isEmbedded
]

{ #category : 'text map' }
GtPdfiType0Font >> newTextMap [
	"INSTRUCTIONS §7.8 rule 3: a Type0 font has no encoding to fall back to"
	^self toUnicodeTextMap
]

{ #category : 'initialization' }
GtPdfiType0Font >> setCMap: aByteSource [
	| operations ranges |
	operations := (GtPdfiContentTokenizer on: aByteSource) operations.
	ranges := GtPdfiCodespace rangesIn: operations.
	cidRanges := self cidRangesIn: operations.
	ranges isEmpty
		ifTrue: 
			[codespace := GtPdfiCodespace twoByte.
			^unsupportedFeatures
				add: 'embedded CMap without codespace ranges (read as 2-byte codes)'].
	codespace := GtPdfiCodespace ranges: ranges
]

{ #category : 'initialization' }
GtPdfiType0Font >> setDocument: aDocument object: anObject [
	super setDocument: aDocument object: anObject.
	descendant := GtPdfiCIDFont
				document: aDocument
				object: ((anObject value resolvedAt: 'DescendantFonts') items
						ifEmpty: [GtPdfiNull absent]
						ifNotEmpty: [:items | items first]) referencedObject
				parent: self.
	self setEncoding: (anObject value at: 'Encoding')
]

{ #category : 'initialization' }
GtPdfiType0Font >> setEncoding: aValue [
	"INSTRUCTIONS §7.3: Identity-H/V and other predefined CMaps are one 2-byte range; an embedded CMap gives its own ranges"
	| name |
	unsupportedFeatures := OrderedCollection new.
	cidRanges := #().
	aValue referencedObject isStream
		ifTrue: 
			[^self setCMap: (aValue referencedObject value
						decodedOr: (GtPdfiDecodedStream bytes: #[] name: 'undecoded CMap'))].
	codespace := GtPdfiCodespace twoByte.
	name := aValue resolved nameOr: aValue shortDescription.
	(#('Identity-H' 'Identity-V') includes: name)
		ifFalse: 
			[unsupportedFeatures
				add: 'predefined CMap ' , name , ' (read as 2-byte codes)']
]

{ #category : 'content' }
GtPdfiType0Font >> textSpaceWidthOf: aCode ifUnknown: aBlock [
	"INSTRUCTIONS §7.4: a Type0 font takes its widths from its descendant (/W, /DW)"
	^(descendant widthOfCid: (self cidOf: aCode)) / 1000
]

{ #category : 'accessing' }
GtPdfiType0Font >> unsupportedFeatures [
	^unsupportedFeatures
]

{ #category : 'views' }
GtPdfiType0Font >> widthRows [
	^descendant widthRows
]
