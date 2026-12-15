"
I am signalled when an image file cannot be used: bytes that are not a JPEG, a JPEG without a SOF0-SOF2 frame before its scan, a cut-off frame header, or a component count other than 1 or 3.
"
Class {
	#name : 'GtPdfwUnsupportedImageError',
	#superclass : 'Error',
	#category : 'GtPdfw-Model',
	#package : 'GtPdfw-Model'
}
