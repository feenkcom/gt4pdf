"
I am an xref table in the file, from the xref keyword to its last row, holding the GtPdfiXrefTable read from it.
"
Class {
	#name : 'GtPdfiXrefTableSegment',
	#superclass : 'GtPdfiSegment',
	#instVars : [
		'section'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'instance creation' }
GtPdfiXrefTableSegment class >> range: aRange section: anXrefTable [
	^(self range: aRange) setSection: anXrefTable
]

{ #category : 'views' }
GtPdfiXrefTableSegment >> gtEntriesFor: aView [
	<gtView>
	^(aView forward)
		title: 'Entries';
		question: 'Which entries does this xref table declare, and which of them drift from the objects in the file?';
		priority: 5;
		object: [section];
		view: #gtEntriesFor:
]

{ #category : 'accessing' }
GtPdfiXrefTableSegment >> kindName [
	^'xref'
]

{ #category : 'accessing' }
GtPdfiXrefTableSegment >> section [
	^section
]

{ #category : 'initialization' }
GtPdfiXrefTableSegment >> setSection: anXrefTable [
	section := anXrefTable
]

{ #category : 'testing' }
GtPdfiXrefTableSegment >> startsXrefSectionAt: anOffset [
	^range start = anOffset
]

{ #category : 'accessing' }
GtPdfiXrefTableSegment >> xrefSections [
	^Array with: section
]
