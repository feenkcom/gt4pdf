"
I interpret the operations of a content source in order and keep a copy of the graphics state after each one, so the state before and after any operation can be looked up. I apply the graphics and text state operators and advance the text matrix by the font widths; a code of unknown width marks the state approximate, and a missing font is reported once per source.
"
Class {
	#name : 'GtPdfiContentInterpreter',
	#superclass : 'Object',
	#instVars : [
		'source',
		'state',
		'states',
		'savedStates',
		'reportsUnresolvedFont'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiContentInterpreter class >> source: aContentSource state: aGraphicsState [
	^self new setSource: aContentSource state: aGraphicsState
]

{ #category : 'text' }
GtPdfiContentInterpreter >> adjustText: aNumber [
	"PDF 32000-1 §9.4.3: a number in a TJ array moves the text by -number/1000 x Tfs x Th"
	state advanceText: aNumber negated / 1000 * state fontSize
				* (state horizontalScaling / 100)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> applyDashEntry: someItems [
	someItems size = 2 ifFalse: [^self].
	state
		dashArray: (someItems first resolved items
				collect: [:each | each resolved numberOr: 0]) asArray
		phase: (someItems last resolved numberOr: 0)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> applyExtGState: anOperation [
	"INSTRUCTIONS §7.4: gs sets /LW /LC /LJ /ML /D /Font and ignores the other entries"
	| parameters |
	parameters := source extGStateNamed: anOperation nameOperand.
	state lineWidth: ((parameters resolvedAt: 'LW') numberOr: state lineWidth).
	state lineCap: ((parameters resolvedAt: 'LC') numberOr: state lineCap).
	state lineJoin: ((parameters resolvedAt: 'LJ') numberOr: state lineJoin).
	state
		miterLimit: ((parameters resolvedAt: 'ML') numberOr: state miterLimit).
	self applyDashEntry: (parameters resolvedAt: 'D') items.
	self applyFontEntry: (parameters resolvedAt: 'Font') items
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> applyFontEntry: someItems [
	someItems size = 2 ifFalse: [^self].
	state
		font: (source document fontNamed: '' in: someItems first)
		named: ''
		size: (someItems last resolved numberOr: 0)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> beginText: anOperation [
	state beginText
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> concatenate: anOperation [
	state ctm: (anOperation matrix multipliedBy: state ctm)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> endText: anOperation [
	state applyTextClip
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> initialColorOf: aColorSpaceName [
	"PDF 32000-1 §8.6.8: the initial colour of a device colour space"
	(#('DeviceRGB' 'CalRGB' 'Lab') includes: aColorSpaceName)
		ifTrue: [^#(0 0 0)].
	aColorSpaceName = 'DeviceCMYK' ifTrue: [^#(0 0 0 1)].
	aColorSpaceName = 'Pattern' ifTrue: [^#()].
	^#(0)
]

{ #category : 'accessing' }
GtPdfiContentInterpreter >> initialState [
	^states first
]

{ #category : 'interpreting' }
GtPdfiContentInterpreter >> interpret: anOperation [
	state := state copy.
	anOperation operator interpret: anOperation with: self.
	states add: state
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> markClip: anOperation [
	state hasPendingClip: true
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> moveText: anOperation [
	state
		moveTextBy: (anOperation number: 1 or: 0) @ (anOperation number: 2 or: 0)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> moveTextSettingLeading: anOperation [
	state leading: (anOperation number: 2 or: 0) negated.
	self moveText: anOperation
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> nextLine: anOperation [
	state nextLine
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> nextLineShowText: anOperation [
	state nextLine.
	anOperation operands
		ifNotEmpty: [:items | items last showFor: anOperation with: self]
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> nextLineShowTextWithSpacing: anOperation [
	anOperation operands size = 3
		ifFalse: [^self nextLineShowText: anOperation].
	state wordSpacing: (anOperation number: 1 or: 0).
	state characterSpacing: (anOperation number: 2 or: 0).
	self nextLineShowText: anOperation
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> paint: anOperation [
	state applyPendingClip
]

{ #category : 'text' }
GtPdfiContentInterpreter >> reportUnresolvedFont: aFont for: anOperation [
	"INSTRUCTIONS §7.3: one finding per source"
	reportsUnresolvedFont ifFalse: [^self].
	reportsUnresolvedFont := false.
	source addFinding: (GtPdfiUnresolvedResourceFinding
				subject: source
				range: anOperation range
				description: (state fontName isEmpty
						ifTrue: 
							['text shown before any Tf (operation ' , anOperation index printString
								, ')']
						ifFalse: 
							['font /' , state fontName , ' is not in the resources (operation '
								, anOperation index printString , ')'])
							, '; codes are read one byte each')
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> restore: anOperation [
	savedStates ifNotEmpty: [state := savedStates removeLast copy]
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> save: anOperation [
	savedStates addLast: state
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setCharacterSpacing: anOperation [
	state characterSpacing: (anOperation number: 1 or: state characterSpacing)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setColor: anOperation [
	state color: (anOperation operands collect: [:each | each colorComponent])
				asArray
		stroking: anOperation operator stroking
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setColorIn: aColorSpaceName of: anOperation [
	state colorSpace: aColorSpaceName stroking: anOperation operator stroking.
	state color: anOperation numbers stroking: anOperation operator stroking
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setColorSpace: anOperation [
	| space |
	space := anOperation nameOperand.
	state colorSpace: space stroking: anOperation operator stroking.
	state color: (self initialColorOf: space)
		stroking: anOperation operator stroking
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setDash: anOperation [
	anOperation operands size = 2 ifFalse: [^self].
	state
		dashArray: (anOperation operands first items
				collect: [:each | each numberOr: 0]) asArray
		phase: (anOperation number: 2 or: 0)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setFlatness: anOperation [
	state flatness: (anOperation number: 1 or: state flatness)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setFont: anOperation [
	| fontName |
	fontName := anOperation nameOperand.
	state
		font: (source fontNamed: fontName)
		named: fontName
		size: (anOperation number: 2 or: state fontSize)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setHorizontalScaling: anOperation [
	state
		horizontalScaling: (anOperation number: 1 or: state horizontalScaling)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setLeading: anOperation [
	state leading: (anOperation number: 1 or: state leading)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setLineCap: anOperation [
	state lineCap: (anOperation number: 1 or: state lineCap)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setLineJoin: anOperation [
	state lineJoin: (anOperation number: 1 or: state lineJoin)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setLineWidth: anOperation [
	state lineWidth: (anOperation number: 1 or: state lineWidth)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setMiterLimit: anOperation [
	state miterLimit: (anOperation number: 1 or: state miterLimit)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setRenderMode: anOperation [
	state renderMode: (anOperation number: 1 or: state renderMode)
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setRenderingIntent: anOperation [
	state renderingIntent: anOperation nameOperand
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setRise: anOperation [
	state rise: (anOperation number: 1 or: state rise)
]

{ #category : 'initialization' }
GtPdfiContentInterpreter >> setSource: aContentSource state: aGraphicsState [
	source := aContentSource.
	state := aGraphicsState.
	states := OrderedCollection with: aGraphicsState.
	savedStates := OrderedCollection new.
	reportsUnresolvedFont := true
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setTextMatrix: anOperation [
	state setTextMatrix: anOperation matrix
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> setWordSpacing: anOperation [
	state wordSpacing: (anOperation number: 1 or: state wordSpacing)
]

{ #category : 'text' }
GtPdfiContentInterpreter >> showString: aString for: anOperation [
	"PDF 32000-1 §9.4.4: tx = ((w0 x Tfs) + Tc + Tw) x Th, Tw only for the single-byte code 32"
	| font scale |
	font := state font.
	font reportUnresolvedFor: anOperation to: self.
	state renderMode >= 4 ifTrue: [state hasTextClip: true].
	scale := state horizontalScaling / 100.
	(font codespace codesOf: aString bytes) do: 
			[:code |
			| width |
			width := font textSpaceWidthOf: code
						ifUnknown: 
							[state isApproximate: true.
							0].
			state
				advanceText: (width * state fontSize + state characterSpacing
						+ (code = #[32] ifTrue: [state wordSpacing] ifFalse: [0])) * scale]
]

{ #category : 'effects' }
GtPdfiContentInterpreter >> showText: anOperation [
	anOperation operands do: [:each | each showFor: anOperation with: self]
]

{ #category : 'accessing' }
GtPdfiContentInterpreter >> source [
	^source
]

{ #category : 'accessing' }
GtPdfiContentInterpreter >> state [
	^state
]

{ #category : 'accessing' }
GtPdfiContentInterpreter >> stateAfter: anOperation [
	^states at: anOperation index + 2
]

{ #category : 'accessing' }
GtPdfiContentInterpreter >> stateBefore: anOperation [
	^states at: anOperation index + 1
]
