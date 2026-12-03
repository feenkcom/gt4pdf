# gt4pdf
GtPdfi is a PDF inspector and differ for [Glamorous Toolkit](https://gtoolkit.com). It reads a PDF at the level of the file
format (objects, cross-reference tables, content-stream operations, fonts and images), lets you explore every part of it in
the inspector, and compares two PDFs operation by operation, explaining each difference: text changed or moved, an image
replaced, a transform rescaled, only metadata touched. With the optional mutool (MuPDF) backend it also renders the pages,
links glyphs to the operations that drew them and finds the differing pixels.

![Two versions of a letter side by side: the replaced signature is outlined, with the changed operation and the differing pixel cells](data/screenshots/signature-replaced-side-by-side.png)

*Showcase 01: a letter issued again with another signature. GtPdfi reports one changed operation (the `cm` that scales
the image) and 72 differing pixel cells at raster scale 2, all around the signature.*

## Generated from a specification
The code in `src/` is generated from the specification, not written by hand. The specification is the Lepiter database
"gt4pdf Spec" (`lepiter-spec/`), exported to `spec/COMMON.md` (the rules shared by both parts), `spec/INSTRUCTIONS.md`
(Part A, GtPdfi) and `spec/WRITER.md` (Part B, GtPdfw: a PDF writer whose every step can be explored, and an exporter of
Lepiter pages and databases as PDF books; specified, not implemented yet), together with their fixtures, facts, schema and
reference scripts in `spec/`. A change starts in the specification; the code follows it.

## Repository
- `src/`: the packages `GtPdfi-Model` (scanner, object model, diff), `GtPdfi-Mutool` (the mutool backend) and
  `GtPdfi-Examples` (examples on the fixtures and the corpus).
- `spec/`: the exported specification, fixtures with their expected facts, a generated corpus and reference scripts.
- `lepiter-spec/`: the specification as a Lepiter database.
- `lepiter-gt4pdf/`: the documentation, the Lepiter database "gt4pdf".
- `showcases/`: sixteen pairs of realistic documents with the differences GtPdfi explains, and their generator.
- `data/screenshots/`: images used in this file.

## Installation

```st
Metacello new
	repository: 'github://feenkcom/gt4pdf:main/src';
	baseline: 'Gt4PDF';
	load
```

## Load Lepiter

After installing with Metacello, you will be able to execute

```
#BaselineOfGt4PDF asClass loadLepiter
```

It registers the two Lepiter databases, "gt4pdf" and "gt4pdf Spec".

mutool is optional: GtPdfi looks for it in the image's `libraries-extra` folder (where a Glamorous Toolkit download has it)
and, outside Windows, on the `PATH`. Without it, GtPdfi still reads, inspects and compares PDFs, but shows no renderings, glyphs or pixel
differences.
