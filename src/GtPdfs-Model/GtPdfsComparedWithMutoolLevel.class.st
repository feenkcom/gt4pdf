"
I am the check level of the reader: a document read with a mutool dump whose pages were all read, compared without mismatch, gives my level to the file structure and the operators mutool reports for the page contents.
"
Class {
	#name : 'GtPdfsComparedWithMutoolLevel',
	#superclass : 'GtPdfsCheckLevel',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsComparedWithMutoolLevel >> checks [
	^{GtPdfsMutoolComparison new}
]

{ #category : 'accessing' }
GtPdfsComparedWithMutoolLevel >> label [
	^'compared with mutool'
]
