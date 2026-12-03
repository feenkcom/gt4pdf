"
I am the absent form invocation of a Do operation that paints an image XObject, names a missing XObject or is not expanded. I add no expected units to an expected unit walk, and my view explains the absence.
"
Class {
	#name : 'GtPdfiNoFormInvocation',
	#superclass : 'Object',
	#category : 'GtPdfi-Model',
	#package : 'GtPdfi-Model'
}

{ #category : 'attribution' }
GtPdfiNoFormInvocation >> addExpectedUnitsTo: aWalk [
]

{ #category : 'views' }
GtPdfiNoFormInvocation >> gtOperationsFor: aView [
	<gtView>
	^(GtPdfiViewSupport
		explanation: 'No form invocation: the Do paints an image XObject or names a missing XObject, or it is a form Do that is not expanded (form invocations nest at most 10 levels deep).'
		on: aView
		title: 'Operations'
		priority: 10)
		question: 'Why does this Do operation invoke no form?';
		yourself
]

{ #category : 'printing' }
GtPdfiNoFormInvocation >> printOn: aStream [
	aStream nextPutAll: 'no form invocation'
]
