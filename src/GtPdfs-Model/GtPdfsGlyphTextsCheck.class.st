"
I am oracle check 4: the text of the codes shown on the recorded pages and their forms is that of the glyph runs written. I verify the fonts with their encoding, descendant fonts and ToUnicode map; the oracle reports me only when every page of the file is recorded.
"
Class {
	#name : 'GtPdfsGlyphTextsCheck',
	#superclass : 'GtPdfsWriterOracleCheck',
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsGlyphTextsCheck >> number [
	^4
]

{ #category : 'accessing' }
GtPdfsGlyphTextsCheck >> verifiedText [
	^'check 4: the fonts, with their encoding, descendant fonts and ToUnicode map (the text of the shown codes is that of the glyph runs written; reported only when every page is recorded)'
]

{ #category : 'testing' }
GtPdfsGlyphTextsCheck >> verifiesEntry: anEntryName [
	^#('Font /Encoding' 'Font /DescendantFonts' 'Font /ToUnicode')
		includes: anEntryName
]

{ #category : 'testing' }
GtPdfsGlyphTextsCheck >> verifiesObjectType: aTypeName [
	^aTypeName = 'Font'
]
