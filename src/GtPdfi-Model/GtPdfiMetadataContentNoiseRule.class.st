"
I am the noise rule that hides differences in the content of a stream whose /Type is /Metadata in either document; the stream dictionaries are still compared. I am one of the default noise rules.
"
Class {
	#name : 'GtPdfiMetadataContentNoiseRule',
	#superclass : 'GtPdfiNoiseRule',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'testing' }
GtPdfiMetadataContentNoiseRule >> coversContentOf: aStream and: anotherStream [
	^((aStream at: 'Type') isName: 'Metadata')
		or: [(anotherStream at: 'Type') isName: 'Metadata']
]

{ #category : 'accessing' }
GtPdfiMetadataContentNoiseRule >> description [
	^'the content of /Type /Metadata streams'
]
