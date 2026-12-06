"
I measure nothing.
"
Class {
	#name : 'GtPdfwNoMemoryMeasurement',
	#superclass : 'GtPdfwMemoryPolicy',
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwNoMemoryMeasurement >> description [
	^'memory not measured'
]

{ #category : 'measuring' }
GtPdfwNoMemoryMeasurement >> sample: aLabel [
	
]

{ #category : 'accessing' }
GtPdfwNoMemoryMeasurement >> samples [
	^#()
]
