"
I record that graphics states nest deeper than the conformance of the write mode allows (PDF/A-2: 28), with the depth as my subject (WRITER.md §W5.11).
"
Class {
	#name : 'GtPdfwNestingTooDeep',
	#superclass : 'GtPdfwProblem',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'accessing' }
GtPdfwNestingTooDeep >> statement [
	^'Graphics states are nested ' , subject printString
		, ' deep, more than the conformance allows'
]
