"
I am the check of the reader: GtPdfi read the document with a mutool dump whose pages were all read, and the comparison found no mismatch. I verify the file structure (object numbers, which objects are streams) and only the operators mutool reports for the page contents themselves (verifiesOperator:in:): not those found only in forms or appearances, and not BI, ID and EI, the double quote operator, gs, or a Do of a form (GtPdfiOperator>>#pdfsIsComparedWithMutool).
"
Class {
	#name : 'GtPdfsMutoolComparison',
	#superclass : 'GtPdfsCheck',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'testing' }
GtPdfsMutoolComparison >> isPassedBy: aFileRecord [
	^aFileRecord isComparedWithoutMismatches
]

{ #category : 'accessing' }
GtPdfsMutoolComparison >> verifiedText [
	^'the file structure (object numbers, which objects are streams) and the operators mutool reports for the page contents themselves, in a comparison without disagreement'
]

{ #category : 'testing' }
GtPdfsMutoolComparison >> verifiesFileStructure [
	^true
]

{ #category : 'testing' }
GtPdfsMutoolComparison >> verifiesOperator: aString [
	^self isComparedWithMutool: aString
]

{ #category : 'testing' }
GtPdfsMutoolComparison >> verifiesOperator: aString in: aFileRecord [
	^self isComparedWithMutool: aString in: aFileRecord
]
