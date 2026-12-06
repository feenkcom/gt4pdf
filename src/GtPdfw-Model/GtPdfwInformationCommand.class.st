"
I set the information of the document; the last one wins.
"
Class {
	#name : 'GtPdfwInformationCommand',
	#superclass : 'GtPdfwCommand',
	#instVars : [
		'information'
	],
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}

{ #category : 'instance creation' }
GtPdfwInformationCommand class >> information: aDocumentInformation [
	^self new setInformation: aDocumentInformation
]

{ #category : 'accessing' }
GtPdfwInformationCommand >> description [
	^information description
]

{ #category : 'executing' }
GtPdfwInformationCommand >> executeOn: aTarget [
	aTarget executeInformation: self
]

{ #category : 'accessing' }
GtPdfwInformationCommand >> information [
	^information
]

{ #category : 'initialization' }
GtPdfwInformationCommand >> setInformation: aDocumentInformation [
	information := aDocumentInformation
]
