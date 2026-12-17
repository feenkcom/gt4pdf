"
I am a check level of the writer made of oracle check 5 alone: a written file gives my level only when check 5 ran on its bytes and passed. Reading a file with the mutool backend is not a check.
"
Class {
	#name : 'GtPdfsCheckedByMutoolLevel',
	#superclass : 'GtPdfsCheckLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsCheckedByMutoolLevel >> checks [
	^{GtPdfsMutoolCheck new}
]

{ #category : 'accessing' }
GtPdfsCheckedByMutoolLevel >> label [
	^'checked by mutool'
]
