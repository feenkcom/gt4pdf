"
I am an operation of a path construction operator: m, l, c, v, y, h or re. My operator's geometry answers the points I add, and my Geometry view shows them in user space and in page space.
"
Class {
	#name : 'GtPdfiPathConstructionOperation',
	#superclass : 'GtPdfiPathBuildingOperation',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'operation types' }
GtPdfiPathConstructionOperation >> categoryNoun [
	^'geometry'
]

{ #category : 'views' }
GtPdfiPathConstructionOperation >> gtGeometryFor: aView [
	<gtView>
	^(aView columnedList)
		title: 'Geometry';
		question: 'Which points does this operation add to the path, in user space and in page space?';
		priority: 1;
		items: [operator geometry rowsOf: self];
		column: 'Point'
			text: [:each | each first]
			width: 180;
		column: 'Operands (user space)'
			text: [:each | each second]
			width: 180;
		column: self pageSpaceName capitalized text: [:each | each third]
]

{ #category : 'views' }
GtPdfiPathConstructionOperation >> rowsOfPoints: aCollection [
	^aCollection withIndexCollect: 
			[:each :position |
			Array
				with: 'point ' , position printString
				with: (GtPdfiViewSupport pointText: each)
				with: (GtPdfiViewSupport
						pointText: (self pageSpacePointOf: each in: self stateBefore))]
]
