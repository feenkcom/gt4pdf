"
I am the family of colour operators: CS, cs, SC, SCN, sc, scn, G, g, RG, rg, K and k. Each operator knows whether it sets the stroking or the nonstroking colour; my subclasses set a colour space, colour components or a device colour. My operations are GtPdfiColorOperation instances.
"
Class {
	#name : 'GtPdfiColorOperator',
	#superclass : 'GtPdfiOperator',
	#instVars : [
		'stroking'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiColorOperator class >> familyName [
	^'colour'
]

{ #category : 'instance creation' }
GtPdfiColorOperator class >> name: aString description: aDescription operands: anOperandNames stroking: aBoolean [
	^self
		name: aString
		description: aDescription
		operands: anOperandNames
		stroking: aBoolean
		reportedNames: (Array with: aString)
]

{ #category : 'instance creation' }
GtPdfiColorOperator class >> name: aString description: aDescription operands: anOperandNames stroking: aBoolean reportedNames: anArray [
	^(self
		name: aString
		description: aDescription
		operands: anOperandNames
		blockRole: GtPdfiNoBlockRole new
		reportedNames: anArray) setStroking: aBoolean
]

{ #category : 'vocabulary' }
GtPdfiColorOperator class >> operators [
	"INSTRUCTIONS §4.1: MuPDF reports SC as SCN and sc as scn"
	^
	{GtPdfiColorSpaceOperator
		name: 'CS'
		description: 'set the stroking colour space'
		operands: 'name'
		stroking: true.
	GtPdfiColorSpaceOperator
		name: 'cs'
		description: 'set the nonstroking colour space'
		operands: 'name'
		stroking: false.
	GtPdfiColorComponentsOperator
		name: 'SC'
		description: 'set the stroking colour'
		operands: ''
		stroking: true
		reportedNames: #('SCN').
	GtPdfiColorComponentsOperator
		name: 'SCN'
		description: 'set the stroking colour (or pattern)'
		operands: ''
		stroking: true.
	GtPdfiColorComponentsOperator
		name: 'sc'
		description: 'set the nonstroking colour'
		operands: ''
		stroking: false
		reportedNames: #('scn').
	GtPdfiColorComponentsOperator
		name: 'scn'
		description: 'set the nonstroking colour (or pattern)'
		operands: ''
		stroking: false.
	GtPdfiDeviceColorOperator
		name: 'G'
		description: 'set the stroking colour in DeviceGray'
		operands: 'gray'
		colorSpace: 'DeviceGray'
		stroking: true.
	GtPdfiDeviceColorOperator
		name: 'g'
		description: 'set the nonstroking colour in DeviceGray'
		operands: 'gray'
		colorSpace: 'DeviceGray'
		stroking: false.
	GtPdfiDeviceColorOperator
		name: 'RG'
		description: 'set the stroking colour in DeviceRGB'
		operands: 'red green blue'
		colorSpace: 'DeviceRGB'
		stroking: true.
	GtPdfiDeviceColorOperator
		name: 'rg'
		description: 'set the nonstroking colour in DeviceRGB'
		operands: 'red green blue'
		colorSpace: 'DeviceRGB'
		stroking: false.
	GtPdfiDeviceColorOperator
		name: 'K'
		description: 'set the stroking colour in DeviceCMYK'
		operands: 'cyan magenta yellow black'
		colorSpace: 'DeviceCMYK'
		stroking: true.
	GtPdfiDeviceColorOperator
		name: 'k'
		description: 'set the nonstroking colour in DeviceCMYK'
		operands: 'cyan magenta yellow black'
		colorSpace: 'DeviceCMYK'
		stroking: false}
]

{ #category : 'operation types' }
GtPdfiColorOperator >> operationClass [
	^GtPdfiColorOperation
]

{ #category : 'initialization' }
GtPdfiColorOperator >> setStroking: aBoolean [
	stroking := aBoolean
]

{ #category : 'accessing' }
GtPdfiColorOperator >> stroking [
	^stroking
]

{ #category : 'views' }
GtPdfiColorOperator >> summaryItems [
	^super summaryItems , {'Stroking' -> stroking}
]
