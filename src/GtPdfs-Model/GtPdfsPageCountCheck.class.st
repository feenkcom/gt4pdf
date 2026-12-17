"
I am oracle check 2: GtPdfi finds as many pages as were written. I verify only what GtPdfi reads to find them: the catalog and the page tree (Trailer /Root, Catalog /Pages, Pages /Kids).
"
Class {
	#name : 'GtPdfsPageCountCheck',
	#superclass : 'GtPdfsWriterOracleCheck',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsPageCountCheck >> number [
	^2
]

{ #category : 'accessing' }
GtPdfsPageCountCheck >> verifiedText [
	^'check 2: the catalog and the page tree as GtPdfi finds the pages (Trailer /Root, Catalog /Pages, Pages /Kids)'
]

{ #category : 'testing' }
GtPdfsPageCountCheck >> verifiesEntry: anEntryName [
	"GtPdfi walks /Kids to find the pages; it does not read /Count, and /Parent only for inherited attributes"
	^#('Trailer /Root' 'Catalog /Pages' 'Pages /Kids') includes: anEntryName
]

{ #category : 'testing' }
GtPdfsPageCountCheck >> verifiesObjectType: aTypeName [
	^#('Catalog' 'Pages' 'Page') includes: aTypeName
]
