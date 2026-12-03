"
I am a device colour operator: G, g, RG, rg, K or k. I hold the colour space I set, DeviceGray, DeviceRGB or DeviceCMYK, and the interpreter sets it together with the colour given by my operands, each a level from 0 to 1.
"
Class {
	#name : 'GtPdfiDeviceColorOperator',
	#superclass : 'GtPdfiColorOperator',
	#instVars : [
		'colorSpaceName'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiDeviceColorOperator class >> name: aString description: aDescription operands: anOperandNames colorSpace: aColorSpaceName stroking: aBoolean [
	^(self
		name: aString
		description: aDescription
		operands: anOperandNames
		stroking: aBoolean) setColorSpaceName: aColorSpaceName
]

{ #category : 'interpreting' }
GtPdfiDeviceColorOperator >> interpret: anOperation with: anInterpreter [
	anInterpreter setColorIn: colorSpaceName of: anOperation
]

{ #category : 'accessing' }
GtPdfiDeviceColorOperator >> operandMeanings [
	^operandNames collect: [:each | 'level of ' , each , ', from 0 to 1']
]

{ #category : 'initialization' }
GtPdfiDeviceColorOperator >> setColorSpaceName: aString [
	colorSpaceName := aString
]

{ #category : 'views' }
GtPdfiDeviceColorOperator >> summaryItems [
	^super summaryItems , {'Colour space' -> colorSpaceName}
]
