"
I am the abstract PDF value (PDF 32000-1 §7.3). My subclasses serialize themselves byte for byte by the rules of WRITER.md §W4.2.
"
Class {
	#name : 'GtPdfwValue',
	#superclass : 'GtPdfwSerializable',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'converting' }
GtPdfwValue class >> hexOf: anInteger digits: aCount [
	| digits |
	digits := String new: aCount withAll: $0.
	aCount to: 1
		by: -1
		do: 
			[:index |
			digits at: index
				put: ('0123456789ABCDEF'
						at: ((anInteger bitShift: (aCount - index) * -4) bitAnd: 15) + 1)].
	^digits
]
