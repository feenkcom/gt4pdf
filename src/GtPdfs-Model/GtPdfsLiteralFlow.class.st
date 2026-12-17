"
I follow string literals of the methods of packages to the messages that use them: through arguments of the senders, answers of unary messages, instance and temporary variables and conditional branches, a few steps deep. I answer each literal with the methods it is written in. I follow selectors, not receivers: a literal sent to at:put: counts for every receiver of at:put:, which is why the sides restrict the methods to the models of a type.
"
Class {
	#name : 'GtPdfsLiteralFlow',
	#superclass : 'Object',
	#instVars : [
		'senders',
		'implementors',
		'assignments',
		'returns'
	],
	#category : 'GtPdfs-Model',
	#package : 'GtPdfs-Model'
}

{ #category : 'accessing' }
GtPdfsLiteralFlow class >> depth [
	"How many steps a literal is followed: from a sender to an argument, from an implementor to an answer, from an assignment to a variable"
	^3
]

{ #category : 'instance creation' }
GtPdfsLiteralFlow class >> packageNames: aCollection [
	^self new setPackageNames: aCollection
]

{ #category : 'private' }
GtPdfsLiteralFlow >> addAnsweredLiteralsOf: aMethod depth: anInteger into: aDictionary [
	(returns at: aMethod) do: 
			[:each |
			self
				addLiteralsOf: each
				in: aMethod
				depth: anInteger
				into: aDictionary]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> addLiteral: anObject in: aMethod into: aDictionary [
	(anObject isString and: [anObject isSymbol not])
		ifTrue: [(aDictionary at: anObject ifAbsentPut: [Set new]) add: aMethod]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> addLiteralsAssignedTo: aString in: aBlock depth: anInteger into: aDictionary [
	(assignments at: aString ifAbsent: [#()]) do: 
			[:each |
			(aBlock value: each key)
				ifTrue: 
					[self
						addLiteralsOf: each value
						in: each key
						depth: anInteger
						into: aDictionary]]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> addLiteralsOf: aNode in: aMethod depth: anInteger into: aDictionary [
	anInteger < 0 ifTrue: [^self].
	aNode isLiteralNode
		ifTrue: 
			[^self
				addLiteral: aNode value
				in: aMethod
				into: aDictionary].
	aNode isVariable
		ifTrue: 
			[^self
				addLiteralsOfVariable: aNode
				in: aMethod
				depth: anInteger
				into: aDictionary].
	aNode isMessage
		ifTrue: 
			[^self
				addLiteralsOfMessage: aNode
				in: aMethod
				depth: anInteger
				into: aDictionary].
	aNode isBlock
		ifTrue: 
			[aNode statements isEmpty
				ifFalse: 
					[self
						addLiteralsOf: aNode statements last
						in: aMethod
						depth: anInteger
						into: aDictionary]]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> addLiteralsOfArgument: aString in: aMethod depth: anInteger into: aDictionary [
	| index |
	index := aMethod ast argumentNames indexOf: aString.
	index = 0 ifTrue: [^self].
	(senders at: aMethod selector ifAbsent: [#()]) do: 
			[:each |
			self
				addLiteralsOf: (each value arguments at: index)
				in: each key
				depth: anInteger
				into: aDictionary]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> addLiteralsOfMessage: aNode in: aMethod depth: anInteger into: aDictionary [
	(#(#ifTrue:ifFalse: #ifFalse:ifTrue: #ifTrue: #ifFalse:)
		includes: aNode selector)
			ifTrue: 
				[^aNode arguments do: 
						[:each |
						self
							addLiteralsOf: each
							in: aMethod
							depth: anInteger
							into: aDictionary]].
	aNode arguments isEmpty
		ifTrue: 
			[(implementors at: aNode selector ifAbsent: [#()]) do: 
					[:each |
					self
						addAnsweredLiteralsOf: each
						depth: anInteger - 1
						into: aDictionary]]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> addLiteralsOfVariable: aNode in: aMethod depth: anInteger into: aDictionary [
	| variable |
	variable := aNode variable.
	variable isArgumentVariable
		ifTrue: 
			[^self
				addLiteralsOfArgument: aNode name
				in: aMethod
				depth: anInteger - 1
				into: aDictionary].
	variable isInstanceVariable
		ifTrue: 
			[^self
				addLiteralsAssignedTo: aNode name
				in: [:each | aMethod methodClass includesBehavior: each methodClass]
				depth: anInteger - 1
				into: aDictionary].
	variable isTempVariable
		ifTrue: 
			[self
				addLiteralsAssignedTo: aNode name
				in: [:each | each == aMethod]
				depth: anInteger - 1
				into: aDictionary]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> index: aMethod [
	(implementors at: aMethod selector ifAbsentPut: [OrderedCollection new])
		add: aMethod.
	returns at: aMethod put: OrderedCollection new.
	aMethod ast nodesDo: 
			[:each |
			each isMessage
				ifTrue: 
					[(senders at: each selector ifAbsentPut: [OrderedCollection new])
						add: aMethod -> each].
			each isAssignment
				ifTrue: 
					[(assignments at: each variable name ifAbsentPut: [OrderedCollection new])
						add: aMethod -> each value].
			each isReturn ifTrue: [(returns at: aMethod) add: each value]]
]

{ #category : 'private' }
GtPdfsLiteralFlow >> isArgument: aNode [
	^aNode isVariable and: [aNode variable isArgumentVariable]
]

{ #category : 'querying' }
GtPdfsLiteralFlow >> literalArrayElementsReceiving: aSelector [
	| found |
	found := Dictionary new.
	(senders at: aSelector ifAbsent: [#()]) do: 
			[:each |
			| receiver |
			receiver := each value receiver.
			(receiver isLiteralNode and: [receiver value isArray])
				ifTrue: 
					[receiver value do: 
							[:element |
							self
								addLiteral: element
								in: each key
								into: found]]].
	^found
]

{ #category : 'querying' }
GtPdfsLiteralFlow >> literalsSentTo: aCollection [
	"aCollection holds selector -> argument index pairs; index 0 is the receiver. Answers each string literal that reaches one of them, with the methods it is written in and the methods that send it there, unless they only pass on their own argument"
	| found |
	found := Dictionary new.
	aCollection do: 
			[:pair |
			(senders at: pair key ifAbsent: [#()]) do: 
					[:each |
					| node reached |
					node := self node: each value at: pair value.
					reached := Dictionary new.
					self
						addLiteralsOf: node
						in: each key
						depth: self class depth
						into: reached.
					reached keysAndValuesDo: 
							[:literal :methods |
							| literalMethods |
							literalMethods := found at: literal ifAbsentPut: [Set new].
							literalMethods addAll: methods.
							(self isArgument: node) ifFalse: [literalMethods add: each key]]]].
	^found
]

{ #category : 'private' }
GtPdfsLiteralFlow >> methodsOfPackageNamed: aString [
	"The views (gt methods) only show what the model read or wrote"
	^((self packageOrganizer packageNamed: aString ifAbsent: [^#()]) methods
		reject: [:each | each selector beginsWith: 'gt']) asArray
]

{ #category : 'private' }
GtPdfsLiteralFlow >> node: aMessageNode at: anIndex [
	^anIndex = 0
		ifTrue: [aMessageNode receiver]
		ifFalse: [aMessageNode arguments at: anIndex]
]

{ #category : 'initialization' }
GtPdfsLiteralFlow >> setPackageNames: aCollection [
	| packageMethods |
	packageMethods := (aCollection
				flatCollect: [:each | self methodsOfPackageNamed: each]) asArray.
	senders := Dictionary new.
	implementors := Dictionary new.
	assignments := Dictionary new.
	returns := IdentityDictionary new.
	packageMethods do: [:each | self index: each]
]
