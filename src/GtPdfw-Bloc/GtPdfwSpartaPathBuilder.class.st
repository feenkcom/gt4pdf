"
I build the paths of the recording canvas as GtPdfw paths: relative points resolved, quadratic curves raised to cubic ones, arcs split into cubic curves.
"
Class {
	#name : 'GtPdfwSpartaPathBuilder',
	#superclass : 'Object',
	#traits : 'TSpartaPathBuilder',
	#classTraits : 'TSpartaPathBuilder classTrait',
	#instVars : [
		'builder',
		'rule',
		'isAbsolute',
		'currentPoint',
		'contourStart',
		'hasCurrentPoint'
	],
	#category : 'GtPdfw-Bloc',
	#package : 'GtPdfw-Bloc'
}

{ #category : 'instance creation' }
GtPdfwSpartaPathBuilder class >> evenOdd: aSpartaCanvas [
	^self new setRule: GtPdfwEvenOddRule new
]

{ #category : 'instance creation' }
GtPdfwSpartaPathBuilder class >> winding: aSpartaCanvas [
	^self new setRule: GtPdfwNonZeroRule new
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> absolute [
	isAbsolute := true
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> arcAround: aCenterPoint radius: aRadius startAngle: aStartAngle endAngle: anEndAngle [
	self
		arcAroundAbsolute: (self resolve: aCenterPoint)
		radius: aRadius
		startAngle: aStartAngle
		endAngle: anEndAngle
]

{ #category : 'private' }
GtPdfwSpartaPathBuilder >> arcAroundAbsolute: aCenter radius: aRadius startAngle: aStartAngle endAngle: anEndAngle [
	"WRITER.md §W11.8: arcs become cubic curves of at most 90 degrees; like Skia, a line joins the current point to the arc's start"
	| start sweep count step |
	start := aCenter
				+ ((aRadius * aStartAngle cos) @ (aRadius * aStartAngle sin)).
	hasCurrentPoint
		ifTrue: [(start closeTo: currentPoint) ifFalse: [builder lineTo: start]]
		ifFalse: 
			[builder moveTo: start.
			contourStart := start.
			hasCurrentPoint := true].
	currentPoint := start.
	sweep := anEndAngle - aStartAngle.
	sweep = 0 ifTrue: [^self].
	count := (sweep abs / (Float pi / 2) - 0.000001) ceiling max: 1.
	step := sweep / count.
	1 to: count
		do: 
			[:index |
			self
				arcSegmentAround: aCenter
				radius: aRadius
				from: aStartAngle + (step * (index - 1))
				sweep: step]
]

{ #category : 'private' }
GtPdfwSpartaPathBuilder >> arcSegmentAround: aCenter radius: aRadius from: anAngle sweep: aSweep [
	"The cubic curve of a circular arc: controls along the tangents at 4/3 tan(sweep / 4) of the radius"
	| k endAngle end |
	k := 4 / 3 * (aSweep / 4) tan * aRadius.
	endAngle := anAngle + aSweep.
	end := aCenter + ((aRadius * endAngle cos) @ (aRadius * endAngle sin)).
	builder
		curveTo: end
		via: currentPoint + ((k * anAngle sin) negated @ (k * anAngle cos))
		and: end - ((k * endAngle sin) negated @ (k * endAngle cos)).
	currentPoint := end
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> arcTo: aPoint angle: anAngle cw: isClockwise [
	"The geometry of SkiaPathBuilder>>arcTo:angle:cw: (angle in radians, within -2 pi to 2 pi)"
	| angle target middle normal center radius startAngle endAngle |
	angle := anAngle min: Float pi * 2 max: Float pi * -2.
	angle < 0 ifTrue: [angle := angle + (Float pi * 2) max: 0].
	target := self resolve: aPoint.
	(target closeTo: currentPoint) ifTrue: [^self].
	middle := currentPoint + ((target - currentPoint) / 2.0).
	normal := (target - currentPoint) normal.
	isClockwise ifFalse: [normal := normal negated].
	center := middle
				+ (normal * (currentPoint distanceTo: middle) / (angle / 2.0) tan).
	radius := center distanceTo: target.
	startAngle := (1
				- (((currentPoint distanceTo: center + (radius @ 0)) raisedTo: 2)
						/ (2 * radius * radius))
					min: 1
					max: -1) arcCos.
	currentPoint y <= center y ifTrue: [startAngle := startAngle negated].
	endAngle := isClockwise
				ifTrue: [startAngle + angle]
				ifFalse: [startAngle - angle].
	self
		arcAroundAbsolute: center
		radius: radius
		startAngle: startAngle
		endAngle: endAngle
]

{ #category : 'accessing' }
GtPdfwSpartaPathBuilder >> canvas: aSpartaCanvas [
	"Sparta passes the canvas the path is for; the recorded path does not depend on it"
	
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> close [
	hasCurrentPoint ifFalse: [^self].
	builder close.
	currentPoint := contourStart.
	hasCurrentPoint := false
]

{ #category : 'accessing' }
GtPdfwSpartaPathBuilder >> currentPoint [
	^currentPoint
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> curveVia: aControlPoint and: anOtherControlPoint to: anEndPoint [
	| first second end |
	first := self resolve: aControlPoint.
	second := self resolve: anOtherControlPoint.
	end := self resolve: anEndPoint.
	self ensureContour.
	builder curveTo: end via: first and: second.
	currentPoint := end
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> curveVia: aControlPoint to: anEndPoint [
	"A quadratic curve raised to a cubic one: the controls are 2/3 of the way to the quadratic control"
	| start control end |
	control := self resolve: aControlPoint.
	end := self resolve: anEndPoint.
	self ensureContour.
	start := currentPoint.
	builder
		curveTo: end
		via: start + ((control - start) * 2 / 3)
		and: end + ((control - end) * 2 / 3).
	currentPoint := end
]

{ #category : 'private' }
GtPdfwSpartaPathBuilder >> ensureContour [
	"A segment after a close or at the start begins a contour at the current point, as Skia does"
	hasCurrentPoint ifTrue: [^self].
	builder moveTo: currentPoint.
	contourStart := currentPoint.
	hasCurrentPoint := true
]

{ #category : 'accessing' }
GtPdfwSpartaPathBuilder >> finish [
	^GtPdfwSpartaPath path: builder path rule: rule
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> lineTo: aPoint [
	| target |
	target := self resolve: aPoint.
	self ensureContour.
	builder lineTo: target.
	currentPoint := target
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> moveTo: aPoint [
	| target |
	target := self resolve: aPoint.
	builder moveTo: target.
	currentPoint := target.
	contourStart := target.
	hasCurrentPoint := true
]

{ #category : 'path commands' }
GtPdfwSpartaPathBuilder >> relative [
	isAbsolute := false
]

{ #category : 'private' }
GtPdfwSpartaPathBuilder >> resolve: aPoint [
	"In relative mode every point is relative to the current point, as Skia's moveBy:, lineBy:, quadBy: and cubicBy: are"
	^isAbsolute ifTrue: [aPoint] ifFalse: [currentPoint + aPoint]
]

{ #category : 'initialization' }
GtPdfwSpartaPathBuilder >> setRule: aFillRule [
	builder := GtPdfwPathBuilder new.
	rule := aFillRule.
	isAbsolute := true.
	currentPoint := 0 @ 0.
	contourStart := 0 @ 0.
	hasCurrentPoint := false
]
