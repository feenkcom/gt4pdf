"
I give access to the fixture PDFs of the spec folder: their names, source bytes and stored dump directories, and the files, scans and documents built from them, documents using a GtPdfiDumpBackend on the stored dump. The spec folder defaults to the one of the Iceberg clone of the gt4pdf repository in the image directory and can be set with specDirectory:.
"
Class {
	#name : 'GtPdfiFixtures',
	#superclass : 'Object',
	#classVars : [
		'SpecDirectory'
	],
	#category : 'GtPdfi-Examples',
	#package : 'GtPdfi-Examples'
}

{ #category : 'accessing' }
GtPdfiFixtures class >> document: aName [
	^GtPdfiDocument
		bytes: (self sourceBytes: aName)
		name: aName
		backend: (GtPdfiDumpBackend source: (self dumpSource: aName))
]

{ #category : 'accessing' }
GtPdfiFixtures class >> dumpDirectory: aName [
	^(self fixtureDirectory: aName) / 'dump'
]

{ #category : 'accessing' }
GtPdfiFixtures class >> dumpSource: aName [
	^GtPdfiDirectoryDumpSource on: (self dumpDirectory: aName)
]

{ #category : 'accessing' }
GtPdfiFixtures class >> file: aName [
	^GtPdfiFile bytes: (self sourceBytes: aName) name: aName
]

{ #category : 'accessing' }
GtPdfiFixtures class >> fixtureDirectory: aName [
	^self specDirectory / 'fixtures' / aName
]

{ #category : 'accessing' }
GtPdfiFixtures class >> fixtureNames [
	^#('f1-minimal' 'f2-shapes-and-text' 'f3-incremental-update' 'f4-broken-xref-offsets' 'f5-form-and-widget' 'f6-object-streams' 'f7-moved-a' 'f7-moved-b' 'f8-changed-a' 'f8-changed-b' 'f9-predictor-and-filters' 'f10-inline-images')
]

{ #category : 'fixtures' }
GtPdfiFixtures class >> laterFixtureNames [
	"INSTRUCTIONS §0.4: f12–f22 were added after phase 5 for further rules; like the f11 pair they are not among the fixtureNames of the earlier examples"
	^#('f12-ligatures' 'f13-linearized' 'f14-links' 'f15-render-modes' 'f16-literal-eols' 'f17-direct-annotations' 'f18-object-gaps' 'f19-deleted-rows' 'f20-to-unicode' 'f21-simple-encodings' 'f22-apostrophe-a' 'f22-apostrophe-b')
]

{ #category : 'accessing' }
GtPdfiFixtures class >> scan: aName [
	^GtPdfiScanner scan: (self file: aName)
]

{ #category : 'accessing' }
GtPdfiFixtures class >> sourceBytes: aName [
	^((self fixtureDirectory: aName) / 'source.pdf') binaryContents
]

{ #category : 'accessing' }
GtPdfiFixtures class >> specDirectory [
	"INSTRUCTIONS §11.2: the spec folder of the gt4pdf repository, where Metacello clones it next to the image"
	^SpecDirectory
		ifNil: 
			[FileLocator imageDirectory asFileReference / 'pharo-local' / 'iceberg'
				/ 'feenkcom' / 'gt4pdf'
				/ 'spec']
]

{ #category : 'accessing' }
GtPdfiFixtures class >> specDirectory: aFileReference [
	SpecDirectory := aFileReference
]

{ #category : 'accessing' }
GtPdfiFixtures class >> typedFixtureNames [
	"INSTRUCTIONS §14: the f11 pair is used from phase 5 on, so it is not among the fixtureNames of the earlier examples"
	^#('f11-typed-a' 'f11-typed-b')
]
