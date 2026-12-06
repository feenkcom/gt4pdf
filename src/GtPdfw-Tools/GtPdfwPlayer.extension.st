Extension { #name : 'GtPdfwPlayer' }

{ #category : '*GtPdfw-Tools' }
GtPdfwPlayer >> gtInspectPdfActionFor: anAction [
	<gtAction>
	^(anAction button)
		icon: BrGlamorousVectorIcons inspect;
		label: 'Inspect PDF';
		tooltip: 'Open the current page''s PDF in the inspector, mapped to its commands';
		priority: 11;
		action: 
				[:aButton |
				aButton phlow spawnObject: (self execution currentPageExecution
							ifPageExecution: [:aPageExecution | aPageExecution inspection]
							ifNone: [:aNoPageExecution | aNoPageExecution])]
]

{ #category : '*GtPdfw-Tools' }
GtPdfwPlayer >> gtRenderWithMutoolActionFor: anAction [
	<gtAction>
	^(anAction button)
		icon: BrGlamorousVectorIcons play;
		label: 'Render with mutool';
		tooltip: 'Render the current page''s PDF with mutool (says so when mutool is not available)';
		priority: 10;
		action: 
				[:aButton |
				aButton phlow
					spawnObject: (GtPdfwInspection renderedCurrentPageOf: self execution)]
]
