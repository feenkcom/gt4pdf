"
I am a check level of the writer made of the oracle checks 1 to 4: a written file gives my level to a feature only for the checks that ran on its bytes during the example and passed, and only when the check verifies the feature. A check that fails on purpose gives no credit. The findings of the census's own reading of the file do not count.
"
Class {
	#name : 'GtPdfsCheckedByOracleLevel',
	#superclass : 'GtPdfsCheckLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsCheckedByOracleLevel >> checks [
	^
	{GtPdfsFindingsCheck new.
	GtPdfsPageCountCheck new.
	GtPdfsOperatorsCheck new.
	GtPdfsGlyphTextsCheck new}
]

{ #category : 'accessing' }
GtPdfsCheckedByOracleLevel >> label [
	^'checked by the oracle'
]
