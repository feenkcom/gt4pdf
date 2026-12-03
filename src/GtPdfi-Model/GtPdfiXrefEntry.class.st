"
I am the abstract root of the cross-reference entries: the entry for one object number and generation in an xref section, with its byte range. My subclasses describe what the entry declares and may check it against the scanned objects (consistency, drift, target).
"
Class {
	#name : 'GtPdfiXrefEntry',
	#superclass : 'Object',
	#instVars : [
		'scan',
		'number',
		'generation',
		'range'
	],
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'accessing' }
GtPdfiXrefEntry >> declaredDescription [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiXrefEntry >> driftDescription [
	^''
]

{ #category : 'accessing' }
GtPdfiXrefEntry >> generation [
	^generation
]

{ #category : 'views' }
GtPdfiXrefEntry >> gtEntryFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		properties: 
			[
			{'Number' -> number.
			'Kind' -> self kindName.
			'Generation' -> generation.
			'Declared' -> self declaredDescription.
			'Target' -> self target.
			'Consistent' -> self isConsistent.
			'Drift' -> self driftDescription.
			'Range' -> range}]
		on: aView
		title: 'Entry'
		priority: 10)
		question: 'What does this xref entry declare, which object does it point to, and is it consistent?';
		yourself
]

{ #category : 'views' }
GtPdfiXrefEntry >> gtSourceFor: aView [
	<gtView>
	^(aView forward)
		title: 'Source';
		question: 'Which bytes of the file make up this xref entry?';
		priority: 20;
		object: [range];
		view: #gtSourceFor:
]

{ #category : 'testing' }
GtPdfiXrefEntry >> isConsistent [
	^true
]

{ #category : 'testing' }
GtPdfiXrefEntry >> isFree [
	^false
]

{ #category : 'testing' }
GtPdfiXrefEntry >> isZeroOffset [
	^false
]

{ #category : 'accessing' }
GtPdfiXrefEntry >> kindName [
	^self subclassResponsibility
]

{ #category : 'accessing' }
GtPdfiXrefEntry >> number [
	^number
]

{ #category : 'printing' }
GtPdfiXrefEntry >> printOn: aStream [
	aStream
		print: number;
		space;
		print: generation;
		space;
		nextPutAll: self kindName;
		space;
		nextPutAll: self declaredDescription
]

{ #category : 'accessing' }
GtPdfiXrefEntry >> range [
	^range
]

{ #category : 'accessing' }
GtPdfiXrefEntry >> scan [
	^scan
]

{ #category : 'initialization' }
GtPdfiXrefEntry >> setScan: aScan number: aNumber generation: aGeneration range: aRange [
	scan := aScan.
	number := aNumber.
	generation := aGeneration.
	range := aRange
]

{ #category : 'accessing' }
GtPdfiXrefEntry >> target [
	^GtPdfiNoTarget new
]
