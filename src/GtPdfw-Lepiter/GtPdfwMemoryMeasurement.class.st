"
I sample the old space after a full garbage collection, before the export, before each chapter and after the export.
"
Class {
	#name : 'GtPdfwMemoryMeasurement',
	#superclass : 'GtPdfwMemoryPolicy',
	#instVars : [
		'samples'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'accessing' }
GtPdfwMemoryMeasurement >> description [
	^samples size printString , ' memory samples'
]

{ #category : 'initialization' }
GtPdfwMemoryMeasurement >> initialize [
	super initialize.
	samples := OrderedCollection new
]

{ #category : 'measuring' }
GtPdfwMemoryMeasurement >> sample: aLabel [
	"WRITER.md §W15.9: after a full garbage collection"
	Smalltalk garbageCollect.
	samples add: (GtPdfwMemorySample
				label: aLabel
				oldSpace: Smalltalk vm oldSpace
				freeOldSpace: Smalltalk vm freeOldSpaceSize)
]

{ #category : 'accessing' }
GtPdfwMemoryMeasurement >> samples [
	^samples asArray
]
