"
I am the TIFF predictor 2: every component is stored as its difference to the same component of the pixel on its left, for 1, 2, 4, 8 and 16 bits per component.
"
Class {
	#name : 'GtPdfiTiffPredictor',
	#superclass : 'GtPdfiRowPredictor',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'decoding' }
GtPdfiTiffPredictor >> at: aBit in: aByteArray put: aSample [
	| byteCount |
	bitsPerComponent < 8
		ifTrue: 
			[| index shift mask |
			index := aBit // 8 + 1.
			shift := 8 - bitsPerComponent - (aBit \\ 8).
			mask := (1 bitShift: bitsPerComponent) - 1 bitShift: shift.
			^aByteArray at: index
				put: (((aByteArray at: index) bitAnd: 255 - mask)
						bitOr: (aSample bitShift: shift))].
	byteCount := bitsPerComponent // 8.
	1 to: byteCount
		do: 
			[:offset |
			aByteArray at: aBit // 8 + offset
				put: ((aSample bitShift: (offset - byteCount) * 8) bitAnd: 255)]
]

{ #category : 'printing' }
GtPdfiTiffPredictor >> predictorName [
	^'TIFF'
]

{ #category : 'decoding' }
GtPdfiTiffPredictor >> sampleAt: aBit in: aByteArray [
	"Components of 1, 2 and 4 bits lie inside one byte; those of 8 and 16 bits fill whole bytes, most significant first"
	bitsPerComponent < 8
		ifTrue: 
			[^((aByteArray at: aBit // 8 + 1)
				bitShift: aBit \\ 8 + bitsPerComponent - 8)
					bitAnd: (1 bitShift: bitsPerComponent) - 1].
	^(1 to: bitsPerComponent // 8) inject: 0
		into: [:value :offset | (value bitShift: 8) + (aByteArray at: aBit // 8 + offset)]
]

{ #category : 'decoding' }
GtPdfiTiffPredictor >> unpredictRows: aByteArray [
	"PDF 32000-1 §7.4.4.4, TIFF predictor 2: every component is stored as its difference to the same component of the pixel on its left; a last row cut short is decoded as far as its components go, as MuPDF does"
	| out rowLength modulus |
	out := aByteArray copy.
	rowLength := self rowLength.
	modulus := 1 bitShift: bitsPerComponent.
	0 to: out size - 1
		by: rowLength
		do: 
			[:rowStart |
			| samples |
			samples := columns * colors
						min: (out size - rowStart) * 8 // bitsPerComponent.
			colors to: samples - 1
				do: 
					[:sample |
					| bit left |
					bit := rowStart * 8 + (sample * bitsPerComponent).
					left := bit - (colors * bitsPerComponent).
					self
						at: bit
						in: out
						put: ((self sampleAt: bit in: out) + (self sampleAt: left in: out))
								\\ modulus]].
	^out
]
