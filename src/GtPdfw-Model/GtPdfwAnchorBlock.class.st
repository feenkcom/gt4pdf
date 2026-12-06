"
I define a destination at the page and top of the next block as placed.
"
Class {
	#name : 'GtPdfwAnchorBlock',
	#superclass : 'GtPdfwBlock',
	#instVars : [
		'name'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwAnchorBlock class >> name: aString [
	^self new setName: aString
]

{ #category : 'layout' }
GtPdfwAnchorBlock >> addUnitsTo: aLayout context: aFlowContext [
	aLayout addAnchor: self context: aFlowContext
]

{ #category : 'accessing' }
GtPdfwAnchorBlock >> kindName [
	^'anchor'
]

{ #category : 'accessing' }
GtPdfwAnchorBlock >> name [
	^name
]

{ #category : 'initialization' }
GtPdfwAnchorBlock >> setName: aString [
	name := aString
]

{ #category : 'accessing' }
GtPdfwAnchorBlock >> summaryText [
	^GtPdfwDescriptionText quoted: name
]
