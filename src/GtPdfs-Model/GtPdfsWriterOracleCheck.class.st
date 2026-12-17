"
I am one of the checks of GtPdfwOracle that the census credits by its number: a written file passed me when the oracle performed the check with that number on its bytes during the example and the check passed (GtPdfsCensusRecorder>>#recordCheck:ofBytes:). The numbers are those the oracle gives: 1 findingsCheckOf:, 2 pageCountCheckOf:, 3 operatorsCheckOf:, 4 glyphTextsCheckOf:, 5 mutoolCheckOfPages:.
"
Class {
	#name : 'GtPdfsWriterOracleCheck',
	#superclass : 'GtPdfsCheck',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'testing' }
GtPdfsWriterOracleCheck >> isPassedBy: aFileRecord [
	^aFileRecord hasPassedCheck: self number
]

{ #category : 'accessing' }
GtPdfsWriterOracleCheck >> number [
	"The number of the check in GtPdfwOracle"
	^self subclassResponsibility
]
