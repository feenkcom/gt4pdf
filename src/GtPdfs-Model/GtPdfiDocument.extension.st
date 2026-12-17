Extension { #name : 'GtPdfiDocument' }

{ #category : '*GtPdfs-Model' }
GtPdfiDocument >> gtPdfFeaturesFor: aView [
	<gtView>
	^(aView forward)
		title: 'PDF features';
		question: 'Which features of the PDF specification does this file use, and how does gt4pdf support them?';
		priority: 75;
		object: 
				[GtPdfsUsedFeatures specification: GtPdfsSpecification iso32000
					usage: (GtPdfsDocumentUsage document: self)];
		view: #gtFeaturesFor:
]
