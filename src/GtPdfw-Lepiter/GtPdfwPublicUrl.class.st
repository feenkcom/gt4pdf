"
I am a public base URL: links to pages that are not exported point to the base URL followed by the page's file name.
"
Class {
	#name : 'GtPdfwPublicUrl',
	#superclass : 'GtPdfwPublicUrlPolicy',
	#instVars : [
		'baseUrl'
	],
	#category : 'GtPdfw-Lepiter',
	#package : 'GtPdfw-Lepiter'
}

{ #category : 'instance creation' }
GtPdfwPublicUrl class >> baseUrl: aString [
	^self new setBaseUrl: aString
]

{ #category : 'accessing' }
GtPdfwPublicUrl >> baseUrl [
	^baseUrl
]

{ #category : 'accessing' }
GtPdfwPublicUrl >> description [
	^baseUrl
]

{ #category : 'linking' }
GtPdfwPublicUrl >> linkRunTo: aFileName label: aString style: anInlineStyle ifNone: aBlock [
	"WRITER.md §W11.5: a link to <base URL><file name>, followed by an arrow in monoRegular"
	^GtPdfwLinkRun runs: 
			{GtPdfwTextRun string: aString style: anInlineStyle.
			GtPdfwTextRun
				string: (String with: Character space with: (Character value: 16r2197))
				style: (anInlineStyle withFace: GtPdfwFonts monoRegular)}
		target: (GtPdfwUriTarget uri: baseUrl , aFileName)
]

{ #category : 'linking' }
GtPdfwPublicUrl >> linksToDatabases: aCollectionOfDatabases [
	"WRITER.md §W11.5: index for the main page, otherwise the file-safe title, - and the uid in base 36"
	^aCollectionOfDatabases asIdentitySet asArray flatCollect: 
			[:each |
			(LeExportPageLinksBuilder new)
				database: each;
				build;
				sortedLinks]
]

{ #category : 'initialization' }
GtPdfwPublicUrl >> setBaseUrl: aString [
	baseUrl := aString
]
