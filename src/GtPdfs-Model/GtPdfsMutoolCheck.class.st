"
I am oracle check 5, the check with mutool: mutool reads the written file without repair, messages or findings, and every unit it draws is attributed to an operation. I verify the file structure, the decoding filters, the operators mutool reports for the page contents themselves (not those found only in forms or appearances), and the XObjects and fonts drawn. Reading a file with the mutool backend without me is not a check.
"
Class {
	#name : 'GtPdfsMutoolCheck',
	#superclass : 'GtPdfsWriterOracleCheck',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsMutoolCheck >> number [
	^5
]

{ #category : 'accessing' }
GtPdfsMutoolCheck >> verifiedText [
	^'check 5: the file structure, the decoding filters, the operators mutool reports for the page contents and the XObjects and fonts drawn (mutool reads the file without repair, messages, findings or unattributed units; reported only when it covers every page)'
]

{ #category : 'testing' }
GtPdfsMutoolCheck >> verifiesFileStructure [
	^true
]

{ #category : 'testing' }
GtPdfsMutoolCheck >> verifiesFilter: aString [
	^self isDecodedFilter: aString
]

{ #category : 'testing' }
GtPdfsMutoolCheck >> verifiesObjectType: aTypeName [
	"Images, forms and glyphs are drawn units that the check attributes to their operations"
	^#('XObject' 'Font') includes: aTypeName
]

{ #category : 'testing' }
GtPdfsMutoolCheck >> verifiesOperator: aString [
	"Its findings include the disagreements of the mutool comparison"
	^self isComparedWithMutool: aString
]

{ #category : 'testing' }
GtPdfsMutoolCheck >> verifiesOperator: aString in: aFileRecord [
	^self isComparedWithMutool: aString in: aFileRecord
]
