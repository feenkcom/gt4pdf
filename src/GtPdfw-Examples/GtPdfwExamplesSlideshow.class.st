"
I am a slideshow of two slides for the slideshow case of the Lepiter fixtures.
"
Class {
	#name : 'GtPdfwExamplesSlideshow',
	#superclass : 'Object',
	#category : 'GtPdfw-Examples',
	#package : 'GtPdfw-Examples'
}

{ #category : 'slides' }
GtPdfwExamplesSlideshow >> firstSlide: aSlide [
	<gtSlide>
	^(aSlide title)
		priority: 1;
		titleWithFormat: (('First slide' asRopedText)
					fontName: 'Source Sans Pro';
					fontSize: 30)
]

{ #category : 'slides' }
GtPdfwExamplesSlideshow >> secondSlide: aSlide [
	<gtSlide>
	^(aSlide title)
		priority: 2;
		titleWithFormat: (('Second slide' asRopedText)
					fontName: 'Source Sans Pro';
					fontSize: 30)
]
