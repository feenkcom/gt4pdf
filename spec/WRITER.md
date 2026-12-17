<!-- Generated from the Lepiter database "gt4pdf Spec" (lepiter-spec/). Edit the pages there and export them with the page "Export the instructions". -->

# GtPdfw — instructions for the implementing agent (Part B: writing PDFs)

You will build **GtPdfw**, a PDF writer for Glamorous Toolkit whose every step can be seen, explained and replayed, and on top of it
an exporter of Lepiter pages and whole Lepiter databases as PDF books. This document specifies Part B of the gt4pdf repository. Part A,
GtPdfi, the PDF inspector, is specified in `spec/INSTRUCTIONS.md`; the rules both parts share are in `spec/COMMON.md`. Read `COMMON.md`
completely first, then this document completely. Part B uses Part A as its oracle (§W14.2); you read Part A's document only where a
section here points to it. Follow these instructions literally. Where they leave something open, they say so.

---

## W0. How to work

### W0.1 Scope and phases
Ten phases, W1 to W10 (§W15). Each phase is done by one agent, which stops and reports at the end of its phase (§C0.1, §C0.8). Phase W1
starts from the gt4pdf repository as it is: GtPdfi (Part A) is loaded, complete and unchanged by Part B; GtPdfw does not exist yet.

### W0.2 What is fixed and what you decide
Fixed (do not change, do not extend):
- the layers, packages, public classes and entry points of §W3;
- the serialization and writing-order rules of §W4 (they make the output deterministic; the facts assert them byte for byte);
- the command catalogue of §W6.2 and the bytes each command writes (§W6.4);
- the font rules of §W7; the layout rules and numbers of §W8; the Lepiter rules of §W11;
- the problems of §W12, the views of §W13, the examples and facts of §W14 and the facts files of `spec/writer/`.

You decide:
- method names and internal structure beyond the selectors named here;
- private helper classes, prefixed `GtPdfw` and listed in your phase report, including null objects (`GtPdfwNo…`);
- the visual details of views and tools, within §W13;
- the algorithms behind a rule, as long as the rule and its facts hold.

Record these decisions in the decision log (§C0.5), entries `W-001`, `W-002`, …

### W0.3 Files
| File | What it is | Normative? |
|---|---|---|
| `spec/COMMON.md`, `spec/WRITER.md` | the instructions | yes |
| `spec/INSTRUCTIONS.md` | Part A; read only the sections this document names | for the oracle's selectors |
| `spec/writer/EXPECTED-FACTS.md` | facts of phases W1–W6, computed before the implementation by `spec/writer/check/ref_writer.py` | yes |
| `spec/writer/check/ref_writer.py` | reference computation of those facts (Python 3 standard library) | no — read it when a rule is unclear; the prose wins, and then tell the user |
| `spec/writer/SPARTA-PROBE.md` | the Sparta selectors Bloc was seen to send while drawing book figures (§W11.8) | no — a starting point |

- The implementation folder of Part B is `implementation-writer/` in the repository, unless the message that hands you these
  instructions names another folder. It holds `DECISIONS.md` and `PROGRESS.md` (§C0.5, §C0.6).
- Phases W7 and later **add** sections to `spec/writer/EXPECTED-FACTS.md` for their own facts (§W14.3); they never change the sections of
  W1–W6. Each added fact is checked by an independent means named next to it (mutool `show`/`trace` output, a computation by hand from
  the rule, the GtPdfi inspector, or Python standard-library code added to `spec/writer/check/`). Python is run by you from your shell
  (`python -I`), never from the image; its output is quoted in the facts file.
- Examples build PDFs in memory (§W4.6). The only files examples and evaluations write are under `FileLocator temp / 'gtpdfw'`.
- **Packages in the repository.** At the end of phases W1, W3, W6 and W9 (milestones "plain GT check"), save the GtPdfw packages and
  `BaselineOfGt4PDF` into the repository's `src/` with Iceberg (write the Tonel files to the working copy; never commit, never push),
  then run the plain-GT check of §C6 headless. To write the files without a commit (probe it in W1.6; check with `git status` from the
  shell that only `src/` changed; log what you used):

```pharo
| repository |
repository := IceRepository registry detect: [:each | each name = 'gt4pdf'].
#('GtPdfw-Model' 'GtPdfw-Examples') do: [:each |
	(repository workingCopy includesPackageNamed: each) ifFalse: [repository workingCopy addPackageNamed: each]].
repository index updateDiskWorkingCopy: repository workingCopy diffToReferenceCommit
```

  Adding the GtPdfw packages to `BaselineOfGt4PDF` (§W3.2) is allowed: the phase that
  creates a package adds it. These are the only changes outside the GtPdfw packages that Part B makes.
- **Work folder.** The kickoff message names a work folder outside the repository (in it: the plain GT image of §C6, throw-away copies
  of images, headless scripts and their logs). Phases W1, W3, W6 and W9 may create, run and delete files there with their file tools and
  the shell; §C1's limit on files written by evaluations does not apply to it.
- `COMMON.md`, `INSTRUCTIONS.md` and `WRITER.md` are exported from the Lepiter database "gt4pdf Spec"; everything else under `spec/` is
  kept as files, and only `spec/writer/EXPECTED-FACTS.md` and `spec/writer/check/` are written by Part B agents, as said above.
- In phase W10 the Lepiter store writes the documentation pages into `lepiter-gt4pdf/` (§W17).

### W0.4 Milestones (one line each in the Milestones list of `PROGRESS.md`, §C0.6)

| Phase | Milestones |
|---|---|
| W1 | W1.1 Values and their serialization · W1.2 File writer: header, objects, streams, xref, trailer, `/ID`, modes · W1.3 Document writer, pages and page tree · W1.4 The oracle (checks 1, 2, 5) and the W1 facts pass · W1.5 W1 views · W1.6 Plain GT check · W1.7 Phase report |
| W2 | W2.1 Geometry, colours, alpha, paths · W2.2 Content commands, scripts, page builder, page sources · W2.3 PDF target and state tracker · W2.4 Links and destinations · W2.5 Execution, recording, provenance; oracle check 3 · W2.6 W2 views and facts · W2.7 Phase report |
| W3 | W3.1 TrueType reading · W3.2 GT faces · W3.3 Glyph runs and text commands · W3.4 Font resources, codes, subsets · W3.5 Type0 objects and ToUnicode; oracle check 4 · W3.6 Outlines · W3.7 W3 views and facts · W3.8 Plain GT check · W3.9 Phase report |
| W4 | W4.1 Images · W4.2 Form XObjects · W4.3 Outline, page labels, information · W4.4 Deferred pages · W4.5 W4 views and facts · W4.6 Phase report |
| W5 | W5.1 Debugger probe (§W10.5; stop and ask if it fails) · W5.2 Preview · W5.3 PDF of the current page · W5.4 Command player · W5.5 Inspector link · W5.6 Debugger views and actions · W5.7 Preview views of W2–W4 classes, W5 views and examples · W5.8 Phase report |
| W6 | W6.1 Styles and inline runs · W6.2 Blocks and the flow builder · W6.3 Line breaking · W6.4 Pagination and page templates · W6.5 Table of contents, outline and labels · W6.6 Chapter sources and streaming · W6.7 W6 views and facts · W6.8 Plain GT check · W6.9 Phase report |
| W7 | W7.1 Chapters and their order · W7.2 Text snippets into blocks · W7.3 Annotations, labels, links, code appendix · W7.4 Code snippets and highlighting · W7.5 Raster figures and the figure cache · W7.6 The other snippets, nesting, problems · W7.7 Export result and views · W7.8 W7 examples and facts · W7.9 Phase report |
| W8 | W8.1 Sparta probe · W8.2 Recording canvas: transforms, clips, fills, strokes, alpha, images · W8.3 Text runs as text commands · W8.4 Raster fallback · W8.5 W8 views and examples · W8.6 Phase report |
| W9 | W9.1 GT book exported headless with the oracle passing · W9.2 Measurements · W9.3 Stepping a book chapter and recorded pages · W9.4 Plain GT check · W9.5 Phase report |
| W10 | W10.1 Pages created and linked · W10.2 Pages written · W10.3 Checks of §C5.4 pass · W10.4 Phase report |

---

## W1. Rules for this work

All rules of §C1 apply. Part B adds:

- **Prefix and packages**: the class prefix is `GtPdfw`; the packages are those of §W3.2. `GtPdfw-Model`, `GtPdfw-Bloc` and
  `GtPdfw-Lepiter` never refer to GtPdfi classes; only `GtPdfw-Tools` and `GtPdfw-Examples` do.
- **Determinism**: for the same commands and the same image and font data, the writer writes the same bytes, in any image of the same
  GT version and on any platform. Nothing in the output depends on the time, random numbers, identity hashes, dictionary iteration
  order or the default string comparison; every collection whose order reaches the output has an explicit order in this document. The
  Flate bytes are those of the write mode's deflater, by default `ZLibWriteStream` (pure Smalltalk), a stated dependency. Figures captured from Bloc (§W11.7) are inputs:
  their pixels depend on the platform's rasterizer and on what the examples answer, so Lepiter exports repeat byte for byte only with a
  filled figure cache.
- **Numbers in values and operands** are written only by `GtPdfwInteger` and `GtPdfwReal` (§W4.2). Never write `printString` of a
  `Float` or `Fraction` into a PDF.
- **No silent loss**: whenever the writer cannot do exactly what was asked (a character without a glyph, a link to a page not exported,
  a figure that failed, a figure drawn as raster instead of vector), it does the documented fallback and records a problem (§W12). A
  problem never stops a document; misuse and broken invariants are errors and stop it.
- **Streaming**: objects are written to the output as soon as they are complete (§W4.5). Long-lived structures keep only what §W10.6
  lists. A long-lived object (a problem, a font code, a destination) never refers to a block, a command, a chapter or a figure: it keeps
  a `GtPdfwOriginSummary` (§W6.7) instead.
- **Commands are values**: a command never changes after it is created, refers only to immutable values (numbers, points, rectangles,
  colours, strings, paths, glyph runs, images, forms, link targets, deferred contents, and its origin), never to a `GtPdfwArray` or
  `GtPdfwDictionary`, and executing it on two fresh writers writes the same bytes. Builders (§W6.5, §W8.2) hold the current state; commands carry absolute state.
- **Variants are classes**: write modes, recording policies, halt policies, link targets, list kinds, page-label styles, figure policies,
  public-URL policies, problem kinds, deflaters, missing-glyph policies, width rules, character coverages, document `/ID` rules
  and conformances are class hierarchies, never symbols.
- **Extension methods**: only `GtPdfw-Tools` (protocol `*GtPdfw-Tools`) extends classes of another package, and only those of
  `GtPdfw-Model`, with: `<gtView>` and `<gtAction>` methods that need GtPdfi or mutool, and `GtPdfwExecution>>inspection`. No other
  extension methods, in any GtPdfw package.
- **External processes**: only `GtPdfw-Tools` and the examples run mutool, through `GtPdfiMutoolBackend` and its locations. Everything
  works without mutool (§C2).

**Intended exceptions** to §C1:
- `GtPdfwTrueTypeFile` reads big-endian integers from a `ByteArray` (`unsignedShortAt:bigEndian:` and its own helpers); glyph data
  (`glyf`) stays as byte intervals of the file.
- `GtPdfwFonts` (class side) reads a face on first use and keeps it (the one allowed lazy cache); `resetCache` drops it. The figure
  cache (§W11.7) is a directory, not an accessor.
- In `GtPdfw-Lepiter`, Lepiter objects are foreign: it dispatches with Lepiter's visitors (`acceptVisitor:`), reads
  `LeHtmlTextLine>>kind` and code-block language tokens (Lepiter data, §W11.4), and tests `isKindOf: GtPresenterSlideShowElement` once,
  to recognise a slideshow (§W11.4). Lepiter and Bloc answer `nil` for absent things (`referencedExample`, `snippetElement exception`,
  `language`, `caption`): `GtPdfw-Lepiter` tests them with `isNil` where it receives them and turns them into GtPdfw null objects at once.
  The preview selectors and label selectors of Lepiter data are passed to Phlow (`GtPhlowView>>on:perform:`) and Lepiter (`labelFor:`)
  as they are; GtPdfw sends no `perform:` itself. Nowhere else.
- In `GtPdfw-Bloc`, Sparta objects are foreign: the recording canvas (§W11.8) answers whatever Sparta asks and records only what §W11.8
  lists.
- The memory measurement of §W15.9 uses `Smalltalk vm` statistics and `Smalltalk garbageCollect`.

---

## W2. What the writer is for (short background)

A PDF is written as numbered objects: dictionaries, arrays, streams. Pages point to content streams, which hold postfix drawing operators
(`q`, `cm`, `re`, `f`, `BT`, `Tf`, `Tj`, `Do`…), and to resources: fonts, images, forms and graphics states. At the end come the
cross-reference table, which gives the byte offset of every object, and the trailer (§C2).

The user must be able to see, for any PDF that GtPdfw writes:
- **before it is written**: the commands that will write it, at the level the author chose — a flow of chapters, headings and paragraphs,
  or drawing commands on pages — each one explorable;
- **while it is written**: execute the commands one by one in a player or in the debugger, and see after each one the page so far, the
  operators and bytes the command wrote, the objects written and the graphics state;
- **after it is written**: for every operator, the command that wrote it, and for every command, the block and the Lepiter snippet it came
  from; and the written file, opened in the inspector of Part A, with the same chain.

And the writer must scale: the whole Glamorous Toolkit Book (690 Lepiter pages, 12,074 snippets) is exported to one PDF without keeping
it in memory (§W10.6).

Verified facts this design rests on (measured in plain GT 1.1.725):
- GT ships Source Sans Pro (12 faces) and Source Code Pro (14 faces) as TrueType files (`glyf` outlines, units per em 1000, fsType 0, OFL
  licence), readable as bytes through `BrGlamorousFonts fontSpecifications` (`BrGlamorousFontSpecification>>familyName`, `weight`,
  `isItalic`, `bytes`).
- `ZLibWriteStream` writes zlib data (header `78 5E`, Adler-32), which `/FlateDecode` reads. `MD5 hashMessage:` is pure Smalltalk
  (about 4 MB/s).
- Bloc cannot export an element as vector PDF (`BlSpartaSkiaCanvasBuilder class>>pdf:extent:` is `shouldBeImplemented`), but it draws
  every element through the abstract Sparta canvas protocol, so a canvas of our own can record an element's drawing as commands
  (§W11.8); text elements reach it as glyph runs of the GT fonts, with the same glyph ids and advances as their files.
- Lepiter's export framework (`Lepiter-Export`) builds snippet elements and settles them with a `BlScripter`; `GtPharoStyler`
  highlights Pharo code headless (§W11).
- `mutool draw` of one page costs about 175 ms, mostly process start: fine for checking, too slow for live stepping. Live previews are
  drawn by GtPdfw itself (§W10.1); mutool is the independent check.

---

## W3. Architecture

### W3.1 Layers

```
Lepiter page / database ──► GtPdfwLepiterExport (GtPdfw-Lepiter) ──► chapters of blocks, built on demand (GtPdfwChapterSource)
                                                                        │
Flow level:    GtPdfwFlowBuilder ──► blocks ──► GtPdfwLayout ───────────┤ laid-out pages (boxes that know their blocks)
                                                                        ▼
Drawing level: GtPdfwPageBuilder ──────────────────────────► commands (GtPdfwCommand), from a GtPdfwCommandSource
                                                                        │
                                   GtPdfwExecution runs them one at a time on a target, with a recording policy:
                                      GtPdfwPdfTarget ─► GtPdfwDocumentWriter ─► GtPdfwFileWriter ─► bytes
                                      GtPdfwPreviewTarget ─► GtPdfwPagePreview (drawn by a Bloc element)
                                      records ─► GtPdfwPageRecord / GtPdfwCommandRecord (provenance)
Bloc elements ──► GtPdfwElementFigureBuilder (GtPdfw-Bloc) ──► a raster image, or a form of commands (vector)
```

1. **Objects** (§W4): PDF values, indirect objects, streams, and the streaming file writer that numbers them and writes xref and trailer.
2. **Document** (§W5): the domain objects of a PDF — pages, fonts, images, forms, graphics states, link annotations, destinations,
   outline, page labels, information — each of which knows the objects it writes. `GtPdfwDocumentWriter` owns them while a document is
   written.
3. **Commands** (§W6): immutable steps with absolute state, executed on a target; the PDF target turns them into operators and objects.
4. **Fonts** (§W7): TrueType files, faces, glyph runs, codes and subsets.
5. **Layout** (§W8): blocks laid out into pages, producing commands.
6. **Tools** (§W10): preview, player, PDF of the current page, debugger, link to the inspector.
7. **Lepiter export** (§W11): Lepiter pages and databases as chapters of blocks, with figures from Bloc elements.

Both models the user asked to compare are present, at different levels: the **domain objects** of §W5 are the nouns of a PDF (what it
consists of); the **commands** of §W6 are the verbs (the steps that build it). Commands are what you see before and while writing; domain
objects are what you explore while and after writing. A text command refers to a font face; the font resource keeps which codes the
commands used.

### W3.2 Packages

| Package | Contains | May use |
|---|---|---|
| `GtPdfw-Model` | layers 1–5, executions and recording, the preview, the command player, the debugger halt (`GtPdfwCommandHalt`) with its debugger views and actions (§W10.5), all their views | Pharo, GT (Bloc, Brick, Phlow, Sparta-Core API, the GT debugger) |
| `GtPdfw-Bloc` | element figures: raster capture (W7) and the recording Sparta canvas (W8) | GtPdfw-Model, Bloc, Sparta, Skia |
| `GtPdfw-Lepiter` | layer 7 | GtPdfw-Model, GtPdfw-Bloc, Lepiter (`Lepiter-Core`, `Lepiter-Export`, `Lepiter-HTML` for `LeHtmlTextLine`), GT coder (`GtPharoStyler`, `GtPharoSnippetCoder`, `GtPharoMethodCoder`), GT (Bloc, Brick, Phlow, Presenter) |
| `GtPdfw-Tools` | the inspector link, the views and actions that run GtPdfi or mutool | GtPdfw-Model, GtPdfi-Model, GtPdfi-Mutool |
| `GtPdfw-Examples` | all examples, the oracle (§W14.2), the Lepiter fixtures (§W14.4) | all of the above |
| `GtPdfs-Model` | the specification catalog, the support derived from the code, the census and their views | GtPdfi-Model, GtPdfi-Mutool, GtPdfw-Model |
| `GtPdfs-Examples` | the examples and checks of the catalog and the census, and the export of the spec instructions (`GtPdfsInstructionsExport`) | all of the above, GT (`GtLLepiterContentExporter` of Gt4LlmCore, Iceberg) |

`BaselineOfGt4PDF` loads them after the GtPdfi packages, in the order of the table; each phase adds the packages it creates (§W0.3). The GtPdfs packages are loaded last and belong to no phase. GtPdfw-Model has one hook for them, the current value of `GtPdfwCurrentFileRecorder`, a dynamic variable whose default, `GtPdfwNoFileRecorder`, does nothing: `GtPdfwFileWriter>>finishWithRoot:info:` hands it every finished file writer, and the oracle of GtPdfw-Examples reports to it each check it performs, with the bytes it checked (`recordCheck:ofBytes:`).
Nothing in GtPdfi refers to GtPdfw.

### W3.3 Entry points (exact selectors)

```pharo
"Drawing level"
script := GtPdfwScript new.
script page: GtPdfwPageSize a4 do: [:page | page ... ].   "page is a GtPdfwPageBuilder (§W6.5)"
script commands.                                          "the commands, before anything is written"
script pdfBytes.                                          "readable mode, no recording; a ByteArray"
script pdfBytesIn: aWriteMode.                            "GtPdfwReadableMode new or GtPdfwCompactMode new"
script execution.                                         "a finished GtPdfwExecution, readable mode, GtPdfwRecordAll (examples use it)"
script writeTo: aFileReference.                           "compact mode, no recording"
script writeTo: aFileReference mode: aWriteMode.          "with the options of the mode (§W4.4)"
GtPdfwPageSource                                          "abstract: pages produced on demand for long drawing-level documents (§W6.5)"
GtPdfwDocument                                            "abstract: what a script and a flow document share (§W6.6)"

"Flow level"
document := GtPdfwFlowDocument new.
document title: 'A small book'.
document chapter: 'Getting started' do: [:flow | flow ... ].   "flow is a GtPdfwFlowBuilder (§W8.2); evaluated at once"
document chapterSource: aChapterSource.                    "chapters built on demand (§W8.6)"
document commandSource.                                    "a new GtPdfwLayoutCommandSource: lays out lazily"
document pdfBytes. document execution. document writeTo: aFileReference. document writeTo: aFileReference mode: aWriteMode.
document chapterAt: 3.                                     "a flow document with chapter 3 alone (§W10.7)"

"Executing, stepping, inspecting (§W6.6, §W10)"
execution := GtPdfwExecution source: aCommandSource target: aTarget recording: aRecordingPolicy.
execution step. execution run. execution runToEndOfPage. execution runTo: anIndex.
GtPdfwPlayer on: script.  GtPdfwPlayer on: (document chapterAt: 3).
execution debug.                                           "opens the GT debugger on a new process (§W10.5)"
execution inspection.                                      "GtPdfw-Tools: the written bytes in GtPdfi, mapped to commands (§W10.4)"

"Lepiter (§W11)"
export := GtPdfwLepiterExport page: aLePage.
export := GtPdfwLepiterExport pages: aCollectionOfLePages title: aString.
export := GtPdfwLepiterExport database: aLeDatabase.
export flowDocument.                                       "the flow document, before anything is built"
export exportToBytes.                                      "a GtPdfwLepiterExportResult with its bytes"
export exportTo: aFileReference.                           "a GtPdfwLepiterExportResult with its file"

"Any GT element as a figure (§W11.7)"
GtPdfwElementFigureBuilder element: anElement width: aNumber policy: aFigurePolicy
                                                           "answers a GtPdfwFigureResult: a GtPdfwFigure (image or form,
                                                            natural size, problems) or a GtPdfwFailedFigure"
```

---

## W4. Objects and the file writer (phase W1)

### W4.1 Values and objects
Abstract `GtPdfwValue`; concrete: `GtPdfwNull` (`GtPdfwNull value`), `GtPdfwBoolean` (`GtPdfwBoolean true`, `false`), `GtPdfwInteger`,
`GtPdfwReal`, `GtPdfwName`, `GtPdfwLiteralString`, `GtPdfwHexString`, `GtPdfwArray`, `GtPdfwDictionary`, `GtPdfwReference`. Also
`GtPdfwStream` (a dictionary and its data; only ever the value of an indirect object) and `GtPdfwIndirectObject` (a reference and a
value). Each value answers `pdfBytes` (a `ByteArray`) and writes itself with `writeOn: aGtPdfwByteSink`. Values are immutable except
`GtPdfwArray` and `GtPdfwDictionary`, which are filled while an object is built; writing marks them written, and a later change raises
`GtPdfwWriterError`.

### W4.2 Serialization rules (exact; the facts assert them byte for byte)
1. **Integers**: decimal, `-` for negatives.
2. **Reals** (`GtPdfwReal value: aNumber`): `n := (aNumber * 10000) rounded`, computed on the exact value (a `Float` is first converted
   with `asTrueFraction`; NaN and infinities raise `GtPdfwWriterError`); `rounded` rounds half away from zero. A `Float` may be computed in Float arithmetic when that gives the same `n`: the exact computation is needed only when the product lies within rounding error of a half, or is too large for that error to be bounded. If `n = 0`, write `0`.
   Otherwise write `-` when `n < 0`, then `n abs // 10000`, and when `n abs \\ 10000 ~= 0`, `.` and that remainder as four digits
   zero-padded on the left, with trailing zeros removed. Examples: `0.5` → `0.5`, `1/3` → `0.3333`, `2/3` → `0.6667`, `0.05` → `0.05`,
   `-0.5` → `-0.5`, `-0.00004` → `0`, `-0.00005` → `-0.0001`, `12.0` → `12`, `-1.25` → `-1.25`. A decimal literal such as `0.00015` is a
   `Float` slightly below the decimal value and gives `0.0001`; the layout therefore computes with integers and Fractions (§W8).
3. **Names** (`GtPdfwName named: aString`): `/`, then the UTF-8 bytes of the string, every byte outside `16r21`–`16r7E` and every byte of
   `#()<>[]{}/%` written `#` and two uppercase hex digits: `GtPdfwName named: 'A B'` → `/A#20B`. An empty name raises `GtPdfwWriterError`.
4. **Literal strings**: `(`, the bytes with `\` → `\\`, `(` → `\(`, `)` → `\)`, bytes below `16r20` and above `16r7E` → `\` and three
   octal digits, `)`. A destination name is the literal string of its UTF-8 bytes (everywhere it is written). A URI is the literal string
   of its bytes after every character outside `16r21`–`16r7E` has been percent-encoded from its UTF-8 bytes.
5. **Hex strings**: `<`, two uppercase hex digits per byte, `>`. Used for glyph codes (§W7.4) and `/ID`.
6. **Text strings** (outline titles, information, §W5): `GtPdfwLiteralString textString: aString` — when every character is in
   `16r20`–`16r7E`, those bytes; otherwise `FE FF` followed by UTF-16BE (surrogate pairs above `16rFFFF`).
7. **Arrays**: `[`, elements separated by one space, `]`; empty `[]`. **Dictionaries**: `<<`, a space, the `/Key value` pairs separated
   by one space, a space, `>>`; empty `<< >>`. Keys in insertion order; adding an existing key replaces its value in place. In readable
   mode (§W4.4) a dictionary with more than 4 entries is written `<<` LF, one `/Key value` LF per entry, `>>`, without indentation; a
   nested dictionary follows the same rule by its own entry count. Arrays always stay on one line.
8. **References**: `N 0 R`. The generation is always 0.
9. **Indirect objects**: `N 0 obj` LF, the value, LF, `endobj` LF.
10. **Streams**: the dictionary, LF, `stream` LF, the data, LF, `endstream`. The dictionary holds the keys this document lists for it,
    in that order, then `/Length` (the byte count of the written data, always a direct integer: a stream's data is complete before it is
    written), then `/Filter /FlateDecode` when compressed (`/Filter /DCTDecode` for JPEG data). Examples here that show `/Length` or
    `/Filter` elsewhere only list the keys.
11. Line ends are LF everywhere.
12. `null`, `true`, `false`.

### W4.3 The file writer
`GtPdfwFileWriter on: aGtPdfwByteSink` writes one file, in the write mode of its sink:
- **Header**: `%PDF-` and the mode's header version (`1.7` unless changed, §W4.4) LF, then `%` and the bytes `16rE2 16rE3 16rCF 16rD3`, LF.
- **Numbers**: `reserve` answers a `GtPdfwReference` with the next object number (1, 2, 3, …). `write: aValue as: aReference kind:
  aString` writes the indirect object at the current offset and records the offset, the MD5 of the object's bytes (from the `N` of
  `N 0 obj` to the LF after `endobj`, inclusive) and the kind (a short name: `Catalog`, `Pages`, `Page`, `Content`, `Font`, `CIDFont`,
  `FontDescriptor`, `FontFile`, `ToUnicode`, `Image`, `SoftMask`, `Form`, `ExtGState`, `Annotation`, `Outlines`, `OutlineItem`,
  `Names`, `Info`, `Resources`, `AnnotationArray`, `Metadata`, `OutputProfile`). Writing a number twice, or finishing with a reserved number not written, raises
  `GtPdfwWriterError`.
- **Finish** (`finishWithRoot: aReference info: aReferenceOrNoInformation`): `xref` LF, `0 <size>` LF, `0000000000 65535 f` and then one entry
  per object in object-number order, `<offset, 10 digits> 00000 n`, each entry followed by a space and LF (20 bytes); then `trailer` LF,
  the trailer dictionary, always on one line whatever the mode, `<< /Size <size> /Root <ref> /Info <ref> /ID [<id> <id>] >>` (no
  `/Info` without an information dictionary, no `/ID` when the mode's `/ID` rule writes none) LF,
  `startxref` LF, the offset of `xref` LF, `%%EOF` LF.
- **`/ID`**: written by the mode's `/ID` rule (§W4.4). `GtPdfwContentDocumentId` (the default): the MD5 of the concatenation of the
  per-object MD5s, in writing order, written twice as hex strings; `GtPdfwFixedDocumentId bytes: aByteArray` (at least one byte):
  those bytes, twice; `GtPdfwNoDocumentId`: no `/ID`. The file writer's `documentId` is the content MD5 whatever the rule.
- It keeps per object only its offset, its MD5 (16 bytes) and its kind; never the written bytes.

`GtPdfwByteSink` (abstract): `GtPdfwMemorySink` (a `ByteArray` write stream, `contents`) and `GtPdfwFileSink` (`on: aFileReference`: a
binary write stream on `<name>.part`, renamed to the target name by `finish`, so a failed export never leaves a file under the real
name). Both count the position and know the write mode that values are written in (`GtPdfwMemorySink mode:`, `GtPdfwFileSink
on:mode:`): a dictionary or a stream follows the mode of the sink it is written on, and `GtPdfwFileWriter on: aByteSink` writes in its
sink's mode.

### W4.4 Write modes
`GtPdfwWriteMode` (abstract): `GtPdfwReadableMode` and `GtPdfwCompactMode`.
- **Readable** (default of `pdfBytes`, `execution`, the player and the debugger): content streams uncompressed, each content command
  preceded by its comment line (§W6.4), dictionaries by rule 7.
- **Compact** (default of `writeTo:` and of Lepiter exports): content streams compressed, no comment lines (and no command description is built for them), dictionaries on one line.
- In both modes, font files, ToUnicode CMaps, raster image samples and soft masks are compressed; JPEG data is passed through. An
  empty content stream is written empty (not compressed) in both modes.
- Compression: the bytes the mode's deflater answers; the default, `GtPdfwSmalltalkDeflater`, answers what `ZLibWriteStream` writes for
  the whole data at its default level. Every Flate stream of a document (content, font files, ToUnicode CMaps, samples, soft masks,
  the output profile) goes through the deflater of the mode it is written in: a stream asks for Flate with `GtPdfwFlateRequest new`, and when the stream is written the mode resolves it into a `GtPdfwDeflaterEncoding` with its deflater (`aWriteMode flateEncoding`), as it resolves `GtPdfwContentRequest`. A request cannot encode: only the encodings it resolves to (`GtPdfwResolvedEncoding`: `GtPdfwPlainEncoding`, `GtPdfwDeflaterEncoding`, `GtPdfwDctEncoding`) encode data and add the `/Filter` entry.
- **Options.** A mode is a value; each option answers a new mode with the other settings kept: `withDeflater: aDeflater`
  (`GtPdfwDeflater>>deflate: aByteArray` answers the zlib bytes), `withHeaderVersion: aString` (`1.4`, `1.5`, `1.6`, `1.7` or `2.0`,
  default `1.7`; GtPdfw uses soft masks and constant alpha, which need 1.4; another value raises `GtPdfwWriterError`),
  `withDocumentId: aDocumentIdRule` (§W4.3) and `withConformance: aConformance` (`GtPdfwNoConformance` by default, or `GtPdfwPdfA2b`,
  §W5.11; the conformance checks the mode after every option).

### W4.5 Order of reserving and writing (streaming)
1. Header. Reserve the catalog (object 1) and the page-tree root (object 2).
2. When a page begins: reserve its page object, then its content stream.
3. On first use in the document: reserve an image (then its soft mask, when it has one), a form, a graphics state, a font's five objects
   (Type0, CIDFont, descriptor, font file, ToUnicode, in this order). A form's own images, graphics states and fonts are first used when
   the form's commands run (§W5.5).
4. When a page ends: reserve its link annotations in order; write its content stream; then every form, image (followed by its soft mask)
   and graphics state first used on it, interleaved in first-use order; then its link annotations; then the page object. Then drop the
   page's content bytes.
5. At a deferred-pages command: for each of its pages in order, reserve the page object, its resource dictionary, its content stream and
   its annotation array, in this order, and write the page object (§W5.10).
6. At finish: the deferred pages' content (§W5.10: per page its content stream, the forms, images and graphics states first used on it,
   its link annotations, its annotation array, its resource dictionary); then the fonts in first-use order, each in the order of item 3;
   the page tree; the outline (reserve and write the outline dictionary, then its items in pre-order); the name tree (reserved and
   written now); the information dictionary (reserved and written now); with PDF/A-2b the metadata stream and the output profile (§W5.11, each
   reserved and written now); the catalog; xref and trailer.

### W4.6 Bytes and files
`pdfBytes` and `execution` use a `GtPdfwMemorySink`; `writeTo:` uses a `GtPdfwFileSink`.

---

## W5. Document objects (phases W1–W4)

`GtPdfwDocumentWriter on: aFileWriter` writes one document. It owns: the page references, the current page (a `GtPdfwPage`), the font
resources (§W7.4), the image, form and graphics-state registries, the destinations (§W5.6), the outline (§W5.7), the page labels (§W5.8),
the information (§W5.9), the deferred pages (§W5.10) and the problems (§W12). It answers `labelTextOfPageIndex: anInteger` (the page's
label as shown, e.g. `ii` or `3`, by `GtPdfwPageLabel>>textOfPageIndex:`; the page number when there are no labels) and
`destinationPageIndexOf: aName`. Commands reach it only through the PDF target (§W6.3).

### W5.1 Pages (phase W1)
`GtPdfwPage`: its size (`GtPdfwPageSize`, a value with `width` and `height` in points: `a4` is exactly `5952756/10000` ×
`8418898/10000` (written 595.2756 × 841.8898), `letter` 612 × 792, `width:height:`), index (1-based), reference, content bytes so far,
resource names, link annotations. The page object is
`<< /Type /Page /Parent 2 0 R /MediaBox [0 0 w h] /Resources <<…>> /Contents r >>` plus `/Annots [ … ]` when it has links. `/Resources`
lists only what the page uses: `/ExtGState << /GS1 r … >>`, `/Font << /F1 r … >>`, `/XObject << /Im1 r /Fm1 r … >>`, in this key order,
each in first-use order; a page that uses nothing has `/Resources << >>`. An empty page has an empty content stream.

**Resource names**: font names are document-wide (`/F1`, `/F2`, … in the document's first-use order), also inside forms. Image, form and
graphics-state names are per content stream (a page's or a form's): `/Im1`, `/Fm1`, `/GS1`, … in first-use order within that stream.

### W5.2 Page tree and catalog (phase W1)
Object 2 is `<< /Type /Pages /Kids [ … ] /Count n >>` with every page reference in order. The catalog is
`<< /Type /Catalog /Pages 2 0 R >>`, plus, in this order and only when present: `/PageLabels <<…>>`, `/Outlines r` and
`/PageMode /UseOutlines`, `/Names << /Dests r >>`, then `/Metadata r` and `/OutputIntents [ … ]` (PDF/A-2b, §W5.11). A document without pages raises
`GtPdfwWriterError`.

**The empty-page fact.** An A4 document with one empty page, written in readable mode, is exactly the 523 bytes given in
`spec/writer/EXPECTED-FACTS.md` (W1), with its `/ID`.

### W5.3 Graphics states (phase W2)
Alpha is set through graphics states `<< /Type /ExtGState /ca a >>` (fill) and `<< /Type /ExtGState /CA a >>` (stroke), one object
per distinct (kind, alpha) used in the document — alpha 1 included, used when the alpha in effect must go back to 1 — with the alpha by
the real rule. Pharo keeps alpha in 8 bits: `Color red alpha: 0.5` has alpha 127/255 and is written `/ca 0.498`. In PDF the fill alpha
also applies to images and forms; the state tracker sets fill alpha 1 before drawing them (§W6.4).

### W5.4 Images (phase W4)
`GtPdfwImage` (abstract): `GtPdfwRasterImage` and `GtPdfwJpegImage`.
- `GtPdfwRasterImage form: aForm` (32-bit, non-premultiplied ARGB, as `PNGReadWriter` answers), `pngBytes: aByteArray` (read with
  `PNGReadWriter formFromStream:`) and `rgb: aByteArray width: w height: h` (3 bytes per pixel, rows top to bottom, opaque). Written as
  `<< /Type /XObject /Subtype /Image /Width w /Height h /ColorSpace /DeviceRGB /BitsPerComponent 8 /SMask r /Length n /Filter
  /FlateDecode >>` with the RGB samples (`/SMask r` only when a pixel is not fully opaque); the soft mask is `<< /Type /XObject /Subtype
  /Image /Width w /Height h /ColorSpace /DeviceGray /BitsPerComponent 8 /Length n /Filter /FlateDecode >>` with the alpha samples.
- `GtPdfwJpegImage bytes: aByteArray`: `<< /Type /XObject /Subtype /Image /Width w /Height h /ColorSpace c /BitsPerComponent 8 /Length n
  /Filter /DCTDecode >>` with the bytes as they are; width, height and component count from the first SOF0–SOF2 marker (fill bytes
  `16rFF` before a marker are skipped): 1 → `/DeviceGray`, 3 → `/DeviceRGB`. Bytes that are not a JPEG, a JPEG without an SOF0–SOF2
  frame before its scan, and other component counts raise `GtPdfwUnsupportedImageError`.
- Identity (a content key, not `==`; a form, §W5.5, is identified by `==`): the MD5 of the image's kind name, width, height and source bytes (the PNG or JPEG bytes, the RGB samples, or the form's
  `bits asByteArray`). The same picture drawn twice is one object. Figures (§W11.7) give their images the figure-cache key as identity
  instead (`GtPdfwRasterImage rgb:width:height:identity:`), so no MD5 runs over their samples.

### W5.5 Form XObjects (phase W4)
`GtPdfwForm bounds: aRectangle commands: aCollection`: reusable content, `<< /Type /XObject /Subtype /Form /BBox [..] /Resources <<…>>
/Length n >>` and a content stream written by the rules of §W6.4 in its own content-stream resource names (§W5.1). A form may contain
fills, strokes, text, images and balanced groups, not forms, links or destinations; its commands are checked once, when it is made (§W6.3). A form is identified by identity (`==`). Its commands are
executed when its first form command executes (their images, graphics states and fonts are first used then, and their font codes
assigned then); its comment lines carry the 1-based index within the form; the form object is written when that page ends. Vector
figures (§W11.8) are forms.

### W5.6 Destinations and links (phase W2)
- A destination is a name (a `String`) defined on the current page at a top y. Defining records `name → (page reference, top)`. Names
  are unique: a second definition is a problem (`GtPdfwDuplicateDestination`) and keeps the first. At finish the name tree is one object
  `<< /Names [ (name) [page /XYZ 0 top 0] … ] >>`, names sorted by their UTF-8 bytes.
- A link is a rectangle in page coordinates (never transformed by an enclosing group) and a target: `GtPdfwUriTarget uri: aString`
  (`/A << /S /URI /URI (…) >>`) or `GtPdfwDestinationTarget name: aString` (`/Dest (name)`). The annotation is
  `<< /Type /Annot /Subtype /Link /Rect [x1 y1 x2 y2] /Border [0 0 0] /F 4 /A … >>` or `… /F 4 /Dest (…) >>`. The writer keeps the set of
  destination names that links and outline items referred to; at finish each one never defined is a problem (`GtPdfwUndefinedDestination`;
  an outline item's problem has no origin, §W10.6); the annotation or item stays.

### W5.7 Outline (phase W4)
`GtPdfwOutlineItem` (title, destination name, children), kept in memory (titles and names only) and written at finish. Items are added
by level: an item of level n becomes the last child of the last item of level n − 1; level 1 items are roots; a skipped level attaches to
the last available ancestor. Level-1 items are open, all others closed. The outline dictionary is
`<< /Type /Outlines /First r /Last r /Count n >>` with n = the number of level-1 items plus the visible descendants of open items (in this
version: their children). Each item: `/Title /Parent /Prev /Next /First /Last /Count /Dest`, in this order, keys absent when they do not
apply; an item without children has no `/Count`; an open item's `/Count` is the number of its visible descendants; a closed item's is
minus the number of its children.

### W5.8 Page labels (phase W4)
`GtPdfwPageLabel` (abstract): `GtPdfwDecimalLabel`, `GtPdfwLowerRomanLabel`, with an optional prefix and a start (default 1). A label
starts at the next page and holds until the next one; a second label for the same page replaces the first. Written as `/PageLabels
<< /Nums [ 0 << /S /r >> 4 << /S /D >> ] >>` (0-based page indexes; `/S`, then `/P (prefix)` when given, then `/St n` only when not 1).
When the first label starts after page index 0, the array starts with `0 << /S /D >>`. A document without label commands has no
`/PageLabels`.

### W5.9 Information (phase W4)
`GtPdfwDocumentInformation` is a value: `title: aString` (class side) and the options `withTitle:`, `withAuthor:`, `withSubject:`,
`withKeywords:`, `withCreationDate: aDateAndTime`, `withProducer:` and `withoutProducer` each answer a new information; every entry is
optional. Without an information
command a document has no `/Info`. With one, the information dictionary holds the given entries in the order Title, Author, Subject,
Keywords, CreationDate, then `/Producer (GtPdfw)`, unless
`withProducer: aString` changed it or `withoutProducer` left it out; the description (§W6.2) does not show the producer. Text strings by §W4.2 rule 6; the date as `D:YYYYMMDDHHmmSS+HH'mm` (or `Z` for
UTC).

### W5.10 Deferred pages (phase W4)
`GtPdfwDeferredPagesCommand count: n size: aPageSize content: aDeferredContent` adds n pages whose content is known only at finish (the
table of contents, §W8.7). The content is an immutable value. At the command, the target reserves and writes the page objects (§W4.5
item 5) with `/Resources r /Contents r /Annots r`. At finish, before the fonts, the execution asks, for k = 1…n, `aDeferredContent
commandsForPage: k context: aDeferredContext` — the context answers `destinationPageIndexOf: aName` and `labelTextOfPageIndex:` from the
document writer; the execution gets it from its target (`aTarget deferredContext`: the PDF target's comes from its document writer, the
validating target answers `GtPdfwNoDeferredContext`, page index 0, empty label) — and runs for page k a `GtPdfwResumeDeferredPageCommand`
(made by the execution; its `pageIndex` is the index of that page in the document, description `resume deferred page <page index>`),
the answered content commands, and an end page. They are recorded and stepped like any other commands (§W6.6), and write the reserved
content stream, annotation array (`[]` without links) and resource dictionary.

### W5.11 PDF/A-2b
`GtPdfwPdfA2b`, given to a write mode with `withConformance:` (§W4.4), writes the document as PDF/A-2b (ISO 19005-2, level b: the pages
look the same in every conforming reader, for archiving). At finish, after the information dictionary and before the catalog
(§W4.5 item 6), it reserves and writes:
- the **metadata stream**, kind `Metadata`: `<< /Type /Metadata /Subtype /XML /Length n >>`, not compressed, an XMP packet in UTF-8, one
  element per line, LF, no LF after the last line: `<?xpacket begin="` with the byte-order mark `16rFEFF` and
  `" id="W5M0MpCehiHzreSzNTczkc9d"?>`; `<x:xmpmeta xmlns:x="adobe:ns:meta/">`; `<rdf:RDF xmlns:rdf="…">`; one
  `<rdf:Description rdf:about="" …>` declaring the namespaces `pdfaid`, `dc`, `pdf` and `xmp`; `<pdfaid:part>2</pdfaid:part>`;
  `<pdfaid:conformance>B</pdfaid:conformance>`; then one property per entry of the information dictionary (§W5.9), in its key order,
  with the same value: Title `dc:title` and Subject `dc:description` (each in `<rdf:Alt><rdf:li xml:lang="x-default">`), Author
  `dc:creator` (in `<rdf:Seq><rdf:li>`), Keywords `pdf:Keywords`, CreationDate `xmp:CreateDate` (`YYYY-MM-DDTHH:mm:SS`, then `Z` or the
  offset as `+HH:mm`), Producer `pdf:Producer`; `&`, `<` and `>` written `&amp;`, `&lt;`, `&gt;`, and CR `&#xD;` (XML end-of-line handling would turn a raw CR into LF); then the closing elements and
  `<?xpacket end="w"?>`. Without an information command there are no properties;
- the **output profile**, kind `OutputProfile`: `<< /N 3 /Length n /Filter /FlateDecode >>` with an ICC profile GtPdfw builds,
  `GtPdfwSrgbProfile new bytes` (2524 bytes): an ICC version 2.1 display profile of sRGB — header with class `mntr`, colour space
  `RGB `, connection space `XYZ `, the fixed date 2026-01-01 00:00:00, the D50 illuminant; nine tags in this order `desc`
  (`sRGB IEC61966-2.1`), `cprt`, `wtpt` (D65), `rXYZ`, `gXYZ`, `bXYZ` (the IEC 61966-2-1 primaries adapted to D50 with the Bradford
  transform), `rTRC`, `gTRC`, `bTRC` (one shared table of 1024 points of the sRGB decoding function, computed with integers so that every
  platform writes the same bytes); each tag on a four-byte boundary;
- in the catalog, after every other entry: `/Metadata r` and `/OutputIntents [<< /Type /OutputIntent /S /GTS_PDFA1
  /OutputConditionIdentifier (sRGB IEC61966-2.1) /RegistryName (http://www.color.org) /Info (sRGB IEC61966-2.1) /DestOutputProfile r >>]`.

PDF/A-2 needs a header version of at most 1.7 and an `/ID`: a mode with `GtPdfwPdfA2b` and the header version `2.0` or
`GtPdfwNoDocumentId`, in either order of the options, raises `GtPdfwWriterError`. Information text with a character XML cannot hold
(anything but tab, LF, CR, `16r20`–`16rD7FF`, `16rE000`–`16rFFFD` and `16r10000`–`16r10FFFF`) raises `GtPdfwWriterError` at finish.

Everything else GtPdfw writes already meets the rules of PDF/A-2b: every font embedded (`FontFile2`, `/CIDToGIDMap`, `Adobe Identity`
with Identity-H), DeviceRGB and DeviceGray under the sRGB output intent, constant alpha and soft masks (allowed in PDF/A-2), graphics
states with only `ca` and `CA`, link annotations printable (`/F 4`) with URI actions only, the binary header comment and the `/ID`.
Two rules depend on the commands: a character without a glyph shown as `.notdef`, which PDF/A forbids, is still recorded as a problem
(§W7.3; in a vector figure such a run makes the figure raster, §W11.8) — use a substitute policy where conformance matters — and graphics states may nest at most 28 deep: a group, an image or a form
command that goes deeper (counting the `q` around each image and form, and, where a form is drawn, the deepest nesting of its own
commands, `GtPdfwForm>>nestingDepth`) records a `GtPdfwNestingTooDeep` problem with the depth (§W12); the conformance decides
(`allowsNestingDepth:`), so without one nothing is recorded.
The PDF/A limit of 32,767 bytes per string is not checked (one text command of more than 16,383 characters would exceed it).
`spec/writer/check/check_pdfa.py` checks these rules on a written file, with the profile rebuilt independently.

---

## W6. Commands, targets and execution (phases W2–W4)

Phase W2 builds this section except the text commands (W3) and the commands of §W5.4, §W5.5 and §W5.7–5.10 (W4).

### W6.1 Geometry and paint
- Points are Pharo `Point`s in PDF user space: points (1/72 inch), origin at the bottom left of the page, y up. Commands and the page
  builder use these coordinates; only the layout (§W8) works top-down and converts (`y = page height − top`).
- `GtPdfwMatrix` (`a b c d e f`; class side `identity`, `translation: aPoint`, `scale: aNumberOrPoint`, `rotation: degrees`
  (counter-clockwise: `cos sin −sin cos 0 0`); `a * b` is the matrix that applies `a` first, then `b`, i.e. PDF's `[a] × [b]`;
  `isIdentity`). Written as its six reals.
- `GtPdfwPath`, immutable, built by `GtPdfwPathBuilder`: `moveTo:`, `lineTo:`, `curveTo: endPoint via: control1 and: control2` (cubic),
  `close`, `rectangle:`. Segments: `GtPdfwMoveSegment`, `GtPdfwLineSegment`, `GtPdfwCurveSegment`, `GtPdfwCloseSegment`,
  `GtPdfwRectangleSegment`. `bounds` answers the rectangle of all its points (control points included). A fill, stroke or clip with an
  empty path, or with a path that does not start with a move or a rectangle, raises `GtPdfwWriterError` (it has no current point to
  paint from); such a path is still a value.
- Colours are Pharo `Color`s. Pharo keeps 10 bits per component: the components written are those `red`, `green`, `blue` answer, by the
  real rule (`Color gray: 0.4` is written `0.3998 0.3998 0.3998`). A colour's `alpha` (8 bits) draws through graphics states (§W5.3).
- `GtPdfwStrokeStyle` (width, cap, join, dash): caps `GtPdfwButtCap` (0), `GtPdfwRoundCap` (1), `GtPdfwSquareCap` (2); joins
  `GtPdfwMiterJoin` (0), `GtPdfwRoundJoin` (1), `GtPdfwBevelJoin` (2); `GtPdfwDash lengths: anArray phase: aNumber` or `GtPdfwDash
  solid`. `GtPdfwStrokeStyle default`: width 1, butt, miter, solid — the PDF initial state.
- Fill rules: `GtPdfwNonZeroRule` (`f`, `W`), `GtPdfwEvenOddRule` (`f*`, `W*`).

### W6.2 Command catalogue
Every command is immutable and answers `description` (§W6.4), `origin` (§W6.7), `bounds` (in its own user space; `GtPdfwNoBounds` for
commands that draw nothing) and `executeOn: aTarget` (double dispatch: `aTarget executeFill: self`, …).

| Command | Carries | Valid | Description |
|---|---|---|---|
| `GtPdfwBeginPageCommand` | page size | outside a page | `begin page 595.2756 841.8898` |
| `GtPdfwEndPageCommand` | — | inside a page, groups balanced | `end page` |
| `GtPdfwBeginGroupCommand` | transform, clip (`GtPdfwClip path: rule:` or `GtPdfwNoClip`) | inside a page | `group matrix 1 0 0 1 10 20 clip rect 0 0 50 50` |
| `GtPdfwEndGroupCommand` | — | inside an open group | `end group` |
| `GtPdfwFillCommand` | path, colour, fill rule | inside a page | `fill rect 72 700 100 50 rgb 0 0 1` |
| `GtPdfwStrokeCommand` | path, colour, stroke style | inside a page | `stroke path 3 segments rgb 0 0 0 width 2` |
| `GtPdfwTextCommand` | glyph run (§W7.3), baseline origin, colour | inside a page | `text "Hello, PDF" SourceSansPro-Regular 12 at 72 620` |
| `GtPdfwImageCommand` | image, rectangle | inside a page | `image 120x80 in 72 200 200 100` |
| `GtPdfwFormCommand` | form, transform | inside a page | `form 3 commands matrix 1 0 0 1 0 0` |
| `GtPdfwLinkCommand` | rectangle (page coordinates), target | inside a page, not in a form | `link 72 616 60 14 to uri https://gtoolkit.com` |
| `GtPdfwDestinationCommand` | name, top y | inside a page, not in a form | `destination "start" top 800` |
| `GtPdfwOutlineCommand` | title, level, destination name | anywhere | `outline 1 "Start" to "start"` |
| `GtPdfwPageLabelCommand` | page label | outside a page | `page label decimal` |
| `GtPdfwInformationCommand` | information | anywhere; the last one wins | `information "Shapes and text"` |
| `GtPdfwDeferredPagesCommand` | count, page size, deferred content | outside a page | `deferred pages 2` |
| `GtPdfwResumeDeferredPageCommand` | the page index of the deferred page in the document (made by the execution, §W5.10) | at finish, outside a page | `resume deferred page 1` |

**Descriptions** follow the table, with these optional parts added in this order where they apply: for fills `[even-odd]` after the
path and `[alpha a]` after the colour (when alpha < 1); for strokes `[alpha a] [cap round|square] [join round|bevel] [dash [l1 l2 …] p]`
after the width (only values different from the default); for text `rgb r g b [alpha a]` after the position when the colour is not
opaque black; for groups always `group matrix a b c d e f` (the identity included), then `clip <path>` when there is a clip, then
`even-odd` when its rule is even-odd; link targets `to uri <uri>` or `to destination "<name>"`; page labels `page label lower roman|decimal
[prefix "p"] [start n]`.

The **content commands** are begin and end group, fill, stroke, text, image, form, link and destination. Outline and information
commands write nothing in the content, also when they come inside a page. A command in the wrong
place raises `GtPdfwCommandError` with the command and the reason, and so does the end of the source while a page is open.

### W6.3 Targets
`GtPdfwTarget` (abstract) has one `execute…:` method per command class and `finish`. `GtPdfwAbstractValidatingTarget` (abstract)
checks commands and writes nothing; it counts the open groups. Its subclass `GtPdfwValidatingTarget` checks the placement rules of §W6.2
and nothing else; `GtPdfwPreviewTarget page: aPageSize` (draws, §W10.1; it starts inside a page) is its subclass. Its other subclass,
`GtPdfwFormValidatingTarget`, checks the commands of a form once, when `GtPdfwForm bounds:commands:` makes it (§W5.5): it rejects the
commands a form cannot hold (page commands, links, destinations, nested forms and the other document-level commands) and checks that
the form's groups are balanced, so a form with a link or an open group cannot be made, and no target checks a form again.
`GtPdfwContentTarget` (abstract) writes content operators and records what each command wrote; it checks every command first, then
writes. Its subclasses are `GtPdfwPdfTarget on: aDocumentWriter` (writes PDF, §W6.4; it checks with a `GtPdfwValidatingTarget`) and
`GtPdfwFormTarget` (writes a form's content the first time the form is drawn, §W5.5; it checks nothing more).

### W6.4 Bytes written by the PDF target (exact; the facts assert them)
Every operator is written on its own line ending with LF, operands separated by one space, numbers by §W4.2.

**Comment lines (readable mode).** Every content command first writes `%`, a space, its 1-based index in the execution, a space, its
description, LF. A description is ASCII: the command's word (`fill`, `stroke`, `text`, …) and its operands as the table of §W6.2 shows,
numbers by the real rule; a rectangle as `x y width height`; a path that is one rectangle as `rect …`, otherwise `path <n> segments`;
text between `"` with every character outside `16r20`–`16r7E`, and `"` and `\`, written `\u` and four (or six) uppercase hex digits.
A URI is written as in its annotation (percent-encoded, §W4.2 rule 4); every other quoted string (destination names, outline and
information titles) follows the rule for text. Never `printString`, never CR or LF inside.

**The state tracker** (`GtPdfwGraphicsStateTracker`) knows the fill colour, stroke colour, fill and stroke alpha, the stroke style and
the font with its size in effect (a `GtPdfwTextFont`, resource name and size, or `GtPdfwNoTextFont` before the first `Tf`). A page starts from the PDF initial state (black, black, alpha 1, default stroke style, no font); a
**form starts from an unknown state**: there, the first value of each is always written. `q` pushes the tracked state and `Q` pops it.
A state operator is written only when the value differs from the tracked one.

| Command | Bytes |
|---|---|
| begin group | `q`; `a b c d e f cm` unless the transform is the identity; for a clip, the path, then `W` (or `W*`) and `n` on two lines |
| end group | `Q` |
| fill | `/GSn gs` (if the fill alpha changed); `r g b rg` (if changed); the path; `f` or `f*` |
| stroke | `/GSn gs` (if the stroke alpha changed); `r g b RG`; `w`; `J`; `j`; `[lengths] phase d` (each if changed); the path; `S` |
| path segments | `x y m`, `x y l`, `x1 y1 x2 y2 x3 y3 c` (control points, then the end point), `h`, `x y w h re` |
| text | `/GSn gs`, `r g b rg` (if changed); `BT`; `/Fn size Tf` (if changed); `1 0 0 1 x y Tm`; `<codes> Tj`, or `[<codes> adj <codes> …] TJ` when an entry has a non-zero adjustment (thousandths of the text size, positive moves left); `ET`. An empty glyph run writes nothing but its comment line and does not use its font |
| image | `/GSn gs` with fill alpha 1 (if the fill alpha in effect is not 1 or unknown); `q`; `w 0 0 h x y cm`; `/Imn Do`; `Q` |
| form | `/GSn gs` with fill alpha 1 (same condition); `q`; `a b c d e f cm` unless identity; `/Fmn Do`; `Q` |
| link, destination | only the comment line |
| begin page, end page, resume deferred page | nothing in the content |

Text and fills share the PDF fill colour; text, fills, images and forms share the fill alpha; the tracker treats each as one value. A page's or form's content is collected in memory
and written as one stream when the page or form ends. Each `GtPdfwCommandRecord` (§W6.7) also keeps the operator tokens the target wrote
for its command, in order (`operators`).

### W6.5 Scripts, page sources and the page builder (the drawing-level fluent API)
`GtPdfwScript` collects commands in order: `commands` answers them as an `Array`, `commandSource` a new `GtPdfwListCommandSource` over
them each time, `GtPdfwScript commands: anArray` makes one from commands. A script keeps all its commands; long drawing-level documents
use a **page source**: `GtPdfwPageSource` (abstract: `size`, `commandsOfPage: index` answering one page's commands, begin and end page
included) is a command source that asks for each page only when the previous one has been taken.

`GtPdfwPageBuilder` is handed to the block of `page:do:`; it holds the current state and creates commands with that state:

```pharo
script := GtPdfwScript new.
script title: 'Shapes and text'.
script page: GtPdfwPageSize a4 do: [:page |
	page
		fillColor: Color blue;
		fillRectangle: (72 @ 700 extent: 100 @ 50);
		strokeColor: Color black;
		lineWidth: 2;
		strokePath: [:path | path moveTo: 72 @ 650; lineTo: 300 @ 650];
		font: GtPdfwFonts sansRegular size: 12;
		text: 'Hello, PDF' at: 72 @ 620;
		linkText: 'gtoolkit.com' at: 72 @ 600 toUri: 'https://gtoolkit.com';
		transform: (GtPdfwMatrix rotation: 30) do: [:group | group fillRectangle: (300 @ 300 extent: 50 @ 50)];
		clip: (72 @ 400 extent: 100 @ 100) do: [:group | group fillRectangle: (50 @ 380 extent: 200 @ 200)];
		image: (GtPdfwRasterImage form: aForm) in: (72 @ 200 extent: 200 @ 100);
		destination: 'start' top: 800].
script outline: 'Start' level: 1 destination: 'start'.
script pdfBytes
```

Builder messages: `fillColor:`, `strokeColor:`, `lineWidth:`, `lineCap:`, `lineJoin:`, `dash:`, `font:size:`, `fillRectangle:`,
`strokeRectangle:`, `fillPath:` / `strokePath:` (a block receiving a `GtPdfwPathBuilder`), `fillPath:rule:`, `text:at:` (a glyph run with
the current font, §W7.3; without a font it raises `GtPdfwCommandError`), `glyphRun:at:`, `linkText:at:toUri:` and
`linkText:at:toDestination:` (the text, then a link over its bounds: from the baseline plus the descent, a negative number, to the
baseline plus the ascent),
`image:in:`, `form:transform:`, `group:`, `transform:do:`, `clip:do:`, `clip:rule:do:`, `link:toUri:`, `link:toDestination:`,
`destination:top:`. A nested builder starts with its parent's state; its changes do not leak out. Script messages: `page:do:`, `title:`,
`information:`, `outline:level:destination:`, `pageLabel:`; each adds its commands at that point of the script. A page source's
`commandsOfPage:` may start with document-level commands (labels, outline, information) before the begin page.

### W6.6 Execution
`GtPdfwCommandSource` (abstract; `next`, `atEnd`, `pendingCommands` (the list source: the rest; others: an empty collection),
`description`, `problems` (the problems found while the commands were made, such as the layout problems of a flow document; most
sources have none)): `GtPdfwListCommandSource`, `GtPdfwPageSource` and `GtPdfwLayoutCommandSource` (§W8.6).

`GtPdfwExecution source:target:recording:` executes commands one at a time:
- `nextIndex` is the 1-based index of the command the next `step` executes; `nextCommand` is that command, taken from the source in
  advance (`GtPdfwNoCommand` at the end); `currentCommand` is the last executed one (`GtPdfwNoCommand` before the first).
- `step` executes `nextCommand`. When the source is at its end, the execution takes its next commands from the deferred pages
  (§W5.10); each is one step with the next index. The step that executes the last command also finishes the target; then `isFinished`
  is true and `nextCommand` is `GtPdfwNoCommand`. `run` steps until finished. `runTo: n` steps while `nextIndex <= n`. `runToEndOfPage`
  steps up to and including the next `GtPdfwEndPageCommand` (or to the end).
- `pageCount`, `currentPageIndex`, `records` (§W6.7), `bytes` (the sink's contents, for memory sinks), `problems` (the target's, then
  the source's).
- `haltPolicy:` (§W10.5): `GtPdfwNoHalt` (default), `GtPdfwHaltBeforeFirstCommand`.

Conveniences, shared by `GtPdfwScript` and `GtPdfwFlowDocument` through their abstract superclass `GtPdfwDocument` (each answers its own `commandSource`: a `GtPdfwListCommandSource`, a `GtPdfwLayoutCommandSource`): `aScript execution` (and `aFlowDocument execution`) answer a finished execution in readable mode with `GtPdfwRecordAll`;
`pdfBytes`, `pdfBytesIn:`, `writeTo:` and `writeTo:mode:` use `GtPdfwNoRecording`.

### W6.7 Recording, provenance and origins
A recording policy decides which pages are recorded: `GtPdfwNoRecording`, `GtPdfwRecordAll`, `GtPdfwRecordPages pages: anInterval`
(1-based). For a recorded page the execution keeps a `GtPdfwPageRecord`: page index, page reference, the decoded content bytes, and one
`GtPdfwCommandRecord` per command from its begin page to its end page (index, command, the byte interval of its bytes in the decoded
content as a 1-based Pharo `Interval` — comment line included; for begin page, end page, resume deferred page and the commands that
write nothing, the empty interval `(k + 1) to: k`, k the content size when the command runs —, its operator tokens, and the object numbers
and kinds written while it ran: the begin page reserves, the end-page command writes the page's objects). A form command's record also holds a `GtPdfwFormRecord` (the form's content bytes and a command record per form command)
the first time the form is written. With `GtPdfwRecordAll`, document-level commands outside pages get records too (`documentRecords`).
Records belong to the execution, not to the document writer.

The records answer both provenance questions: which bytes a command wrote (`aCommandRecord bytes`), and which command wrote a byte
(`aPageRecord recordAt: anOffset`, a 1-based index into the decoded content, like the intervals).

**Origins.** Commands carry their `origin`: `GtPdfwNoOrigin` (script commands), `GtPdfwBlockOrigin` (block, line index; made by the
layout); a block origin asks its block's own origin for its description, its summary and the rest of its chain. A block's origin is `GtPdfwNoOrigin`, or, for a block made from a Lepiter snippet, a `GtPdfwLepiterSnippetOrigin` (snippet, page; §W11.3). An origin answers `summary`, a `GtPdfwOriginSummary`
(block kind and a one-line description; `GtPdfwLepiterOriginSummary` in `GtPdfw-Lepiter` adds the snippet uid, page uid and page
title) that refers to no block, command or figure. Problems keep an origin summary; font codes keep the first command's index;
destinations keep (page reference, top). Nothing long-lived keeps an origin.

---

## W7. Fonts and text (phase W3)

### W7.1 TrueType files
`GtPdfwTrueTypeFile bytes: aByteArray` reads a TrueType file (`sfnt` version `16r00010000` or `true`). A CFF-based OpenType file (`OTTO`),
a collection (`ttcf`), or a file missing one of `head`, `hhea`, `maxp`, `hmtx`, `loca`, `glyf`, `cmap`, `name`, `post` raises
`GtPdfwUnsupportedFontError` naming what is missing; so does an `OS/2` `fsType` with bit 1 set (restricted embedding).
`GtPdfwTrueTypeFile subsetBytes: aByteArray` reads a subset written by §W7.6: `cmap` is then not required.
It reads:
- `head`: unitsPerEm, bounding box, indexToLocFormat; `hhea`: ascender, descender, lineGap, numberOfHMetrics; `maxp`: numGlyphs; `hmtx`;
  `post`: italicAngle (16.16 fixed), isFixedPitch; `OS/2` (when present): fsType, usWeightClass, sCapHeight (version ≥ 2; otherwise the
  ascender is the cap height);
- `name`: the PostScript name (name ID 6): platform 3 encoding 1 language `16r409`, else any platform 3 encoding 1, else platform 1
  encoding 0; without one, the family name (ID 1) with spaces removed;
- `cmap`: the first of (3,10) format 12, (3,1) format 4, (0,4) format 12, (0,3) format 4;
- `loca`/`glyf`: the byte interval of each glyph; for a composite glyph (numberOfContours < 0) its components (glyph index, the offset of
  its index field, flags, arguments, transform);
- outlines (§W7.7).

### W7.2 Faces
`GtPdfwFontFace file: aTrueTypeFile` gives metrics in whole thousandths of an em: `(value * 1000 / unitsPerEm + (1/2)) floor`, rounded half up as MuPDF reads widths (the GT fonts have
unitsPerEm 1000, so their metrics are the font's values). Widths, advances and line metrics use these integers in the layout and in the PDF alike: viewers read fractional widths differently (MuPDF rounds them, PDFium truncates them, pdf.js keeps them), and whole numbers make every viewer place each glyph where the layout put it (a substitute with zero advance, §W7.3, is the one
deliberate exception). A face also has three settings, each set by an option that answers a copy on the same file (faces are shared: the cached face never
changes, and the copy gets its own font resource, §W7.4): `withMissingGlyphPolicy:` (§W7.3), `withWidthRule:` — `GtPdfwRoundedWidths`
(the default, the rule above) or `GtPdfwFloorWidths` (`(value * 1000 / unitsPerEm) floor`, rounding down also negative metrics), followed by every metric in thousandths,
in the layout and in the PDF — and `withCoverage:` — `GtPdfwFullCoverage` (the default) or `GtPdfwLimitedCoverage characters:
aCollection`, outside which `glyphOf:` answers 0 as if the cmap did not map the character. The Summary view shows the three.
`GtPdfwFonts` (class side, cached, §W1) answers faces from `BrGlamorousFonts fontSpecifications`:
`face: aFamilyName weight: aNumber italic: aBoolean` answers the face of that family and style whose weight is nearest to `aNumber` (ties:
the lighter); shortcuts `sansRegular` (Source Sans Pro 400), `sansItalic`, `sansBold` (700), `sansBoldItalic`, `monoRegular`
(Source Code Pro 400), `monoItalic`, `monoBold`, `monoBoldItalic`. `GtPdfwFontFace fromFile: aFileReference` reads any other TrueType
file. `glyphOf: aCharacter` (cmap; 0 when unmapped or outside the coverage), `textOfGlyph: aGlyphIndex` (the lowest code point the cmap maps to the glyph, as a
one-character string; empty when none).

### W7.3 Glyph runs
`aFace glyphRunFor: aString size: aNumber` answers a `GtPdfwGlyphRun` (face, size, entries): one entry per character (a Pharo
`Character` is a code point): the glyph from the cmap, the character's text, the advance (font units from `hmtx`) and an adjustment (0;
only a run built from its entries, `GtPdfwGlyphRun face:size:entries:missingCharacters:`, has others). A character without a glyph gets its entry from the face's **missing-glyph policy** (`GtPdfwMissingGlyphPolicy`,
`entryFor:of:missing:` and `advanceIn:`): `GtPdfwNotdefForMissingGlyphs new` (the default) gives glyph 0 (`.notdef`) with the
character's text and the advance of glyph 0, and `GtPdfwNotdefForMissingGlyphs withoutText` the same with an empty text (no ToUnicode
entry); both record the character as missing. `GtPdfwSubstituteForMissingGlyphs character: aCharacter zeroAdvance: aBoolean
originalText: aBoolean recordsProblem: aBoolean` gives the glyph of the substitute, with the original character's text or the
substitute's, an advance of 0 or the substitute's, and records the character as missing only when asked; a zero advance changes only
the layout and the run's width, the PDF still advances by the substitute's `/W`. A substitute the face cannot show itself (unmapped,
or outside the coverage) gives what `GtPdfwNotdefForMissingGlyphs new` gives, problem included, whatever the policy says. The layout
measures a character with `widthOfCharacter:`, so it uses the policy's advance. The run records the missing characters;
executing a text command on the PDF target records a `GtPdfwMissingGlyph` (face, character) with the command's origin summary in the
document writer. `GtPdfwGlyphRun glyphs: anArray face: aFace size: aNumber` builds a run from glyph ids, each with the
text `textOfGlyph:` gives (vector figures, §W11.8). `width` answers the width as the `TJ` operator draws it, in points: the sum of the advances (each advance in whole thousandths, §W7.2, `× size / 1000`)
less the adjustments (`adjustment × size / 1000`);
`ascent` and `descent` the face's `hhea` values at the size, in whole thousandths the same way. No kerning, ligatures or shaping (§W16).

### W7.4 Font resources and codes
For each face a document uses, the document writer keeps a `GtPdfwFontResource`: its resource name (§W5.1), the five references of §W4.5,
and its **codes**. A code is assigned to each distinct pair (glyph, text) in first-use order, starting at 1; code 0 is never written; every pair
used, glyph 0 included, gets a code from 1. The content of a page never changes later, and copying text from the PDF gives back the characters, also those the face cannot
show (with the default policy, each gets its own code on glyph 0). Per code the resource keeps the glyph, the text and the index of the first command that used it
(an integer). A text command writes its codes as 2-byte big-endian values in one hex string. A subset holds at most 65,535 glyphs,
`.notdef` included, so more than 65,534 codes in one resource raises `GtPdfwWriterError`.

### W7.5 Font objects (written at finish)
`TAG` is the subset tag: six letters; letter i (1–6) is `$A + (byte i of D \\ 26)`, where D is the MD5 of: the PostScript name in UTF-8,
then for each code 1…n its glyph index as 2 bytes big-endian, the UTF-8 bytes of its text and a 0 byte. `PS` is the PostScript name, `n`
the highest code, widths are the whole thousandths of §W7.2 (integers).
- Type0: `<< /Type /Font /Subtype /Type0 /BaseFont /TAG+PS /Encoding /Identity-H /DescendantFonts [r] /ToUnicode r >>`.
- CIDFont: `<< /Type /Font /Subtype /CIDFontType2 /BaseFont /TAG+PS`
  `/CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >>`
  `/FontDescriptor r /DW w0 /W [1 [w1 … wn]] /CIDToGIDMap /Identity >>`, `w0` the width of glyph 0.
- Descriptor: `<< /Type /FontDescriptor /FontName /TAG+PS /Flags f /FontBBox [..] /ItalicAngle a /Ascent .. /Descent .. /CapHeight ..
  /StemV 80 /FontFile2 r >>`; `f` = 32, + 64 when italicAngle ≠ 0, + 1 when isFixedPitch; the bounding box, ascent, descent and cap
  height in whole thousandths of an em (§W7.2), the italic angle in degrees by the real rule.
- Font file: the subset (§W7.6), `<< /Length1 <subset size> /Length .. /Filter /FlateDecode >>`.
- ToUnicode (compressed): exactly the CMap below, every line ending with LF (the last included), with one `beginbfchar` block per 100
  codes (`<k> beginbfchar` … `endbfchar`), each line `<cccc> <uuuu…>`: the code as 4 uppercase hex digits and its text as UTF-16BE in
  uppercase hex; code 0 and codes with empty text are not listed.

```
/CIDInit /ProcSet findresource begin
12 dict begin
begincmap
/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def
/CMapName /Adobe-Identity-UCS def
/CMapType 2 def
1 begincodespacerange
<0000> <FFFF>
endcodespacerange
3 beginbfchar
<0001> <0048>
<0002> <0065>
<0003> <006C>
endbfchar
endcmap
CMapName currentdict /CIDResource defineresource pop
end
end
```

### W7.6 Subsets
Glyph i of the subset is the glyph of code i for i = 1…n, glyph 0 is `.notdef`; then the components of composite glyphs not yet present:
scan the subset's glyphs in index order from 1 (including those appended while scanning), and append each component, in its glyph's
order, that is not yet present. Component indexes inside copied composite glyphs are rewritten to the new indexes (a component that is
the glyph of several codes uses the lowest). Tables: `glyf` (the glyphs' bytes one after the other, no padding between them); `loca`
(long format, numGlyphs + 1 entries; an empty glyph has equal offsets); `head` (indexToLocFormat 1, checkSumAdjustment recomputed);
`hhea` (numberOfHMetrics = numGlyphs); `hmtx` (a full pair per glyph); `maxp` (numGlyphs); `post` (its original 32-byte header with the
version set to 3.0, nothing after it); and `name`, `OS/2`, `cvt `, `fpgm`, `prep` copied when present; no `cmap`. Fields not named here
are copied from the original. sfnt version `16r00010000`; table records sorted by tag; the tables' data in the order of the records;
searchRange, entrySelector and rangeShift by the OpenType rule; every table, the last included, zero-padded to a multiple of 4 bytes;
table checksums over the padded table (for `head` with checkSumAdjustment 0); `checkSumAdjustment = (16rB1B0AFBA − sum of the whole
file) \\ 2^32`. Composite glyphs that position components by point matching (`ARGS_ARE_XY_VALUES` clear) get their component indexes
rewritten like the others and keep their point numbers.

### W7.7 Outlines (for the preview and the Glyphs views)
`aFace outlineOf: aGlyphIndex` answers a `GtPdfwGlyphOutline`: contours of line and quadratic segments in font units (an implied on-curve
point between two off-curve points; a contour starting off-curve starts at the midpoint), composite glyphs flattened with their offsets
and transforms (point-matched components placed at offset 0); a composite glyph that contains itself, directly or through its
components, raises `GtPdfwUnsupportedFontError`.

---

## W8. Layout and the flow API (phase W6)

### W8.1 Styles
`GtPdfwStyle default` gives every number the layout uses, in points. It is a class with methods; a custom style is a subclass. All
layout arithmetic is exact: integers and Fractions (a decimal value of the tables below is the Fraction it denotes, e.g. 8.5 is 17/2;
widths are the whole thousandths of §W7.2 `× size / 1000`); Floats never enter the layout. Values:

| Element | Face, size | Line height | Space before / after | Other |
|---|---|---|---|---|
| body paragraph | sansRegular 10 | 14 | 0 / 6 | colour black |
| chapter title | sansBold 20 | 26 | 0 / 14 | first block of the chapter's first page |
| heading level 2 / 3 / 4–6 | sansBold 15 / 12.5 / 10.5 | 20 / 17 / 14 | 14 / 6, 12 / 4, 10 / 3 | |
| inline code | mono of the run's weight and style, 0.9 × the block's size | (the block's) | — | background gray 0.93 |
| code block | monoRegular 8.5 | 11 | 6 / 6 | background gray 0.95 over the available width; padding 4 on every side, so the text width is the available width − 8 |
| link text | (the run's face) | | | colour `Color r: 0 g: 0.33 b: 0.67`; a link that cannot be followed gray 0.4 (§W11.5) |
| list | (body) | | 0 / 6 | indent 14 per level; marker `•` (U+2022) or `n.`, in the body colour and in the item's first line's face and size, right-aligned 4 before the text |
| quote | sansItalic 10 | 14 | 0 / 6 | indent 12; bar 2 wide, gray 0.7, its left edge at the quote's left edge, over the quote's height on each page |
| table | sansRegular 9; header sansBold 9 | 12 | 6 / 6 | §W8.4 |
| figure | — | — | 6 / 6 | §W8.4 |
| caption | sansItalic 9 | 12 | 2 / 0 | its lines break at the available width and are centred; it starts 2 below the figure, and the figure's 6 after follows the caption |
| placeholder | sansItalic 9, text gray 0.4 | 12 | 6 / 6 | box over the available width, 0.5 wide gray 0.6, padding 6, text left-aligned |
| nesting | — | — | — | indent 12 per level, at most 5 levels |
| table of contents | sansRegular 10 | 14 | — | title "Contents" sansBold 20, line height 26, then 14 space |

`Color gray: g` gives gray `g`. **Faces within a block**: bold makes the block's face bold, italic makes it italic (bold italic in a bold
heading's italic run); a quote's bold run is sansBoldItalic; inline code uses mono with the run's style and weight: the mono family has two
weights, so a run of weight 600 or more is 700 and any other 400 (`GtPdfwStyle>>monoFaceOfWeight:italic:`).

### W8.2 Blocks and the flow builder (the flow-level fluent API)
Blocks: `GtPdfwParagraphBlock` (inline runs), `GtPdfwHeadingBlock` (level 2–6, inline runs), `GtPdfwCodeBlock` (lines, each an array of
inline runs), `GtPdfwListBlock` (kind `GtPdfwBulletListKind` or `GtPdfwNumberedListKind` with its start number, items of blocks),
`GtPdfwQuoteBlock` (blocks), `GtPdfwTableBlock` (an optional header row and rows; a cell is inline runs), `GtPdfwFigureBlock` (an image
or a form, its natural size in points, caption runs), `GtPdfwIndentBlock` (blocks, one nesting level), `GtPdfwPlaceholderBlock` (inline
runs), `GtPdfwPageBreakBlock`, `GtPdfwAnchorBlock` (destination name). Inline runs: `GtPdfwTextRun` (string, `GtPdfwInlineStyle`) and
`GtPdfwLinkRun` (runs, target). `GtPdfwInlineStyle` is a value: face, size, colour, background (`Color` or `GtPdfwNoBackground`). Every
block has an `origin` (§W6.7); its runs have none. `GtPdfwChapter`: title, level (1 by default), destination name, blocks, origin.

```pharo
document := GtPdfwFlowDocument new.
document title: 'A small book'.
document chapter: 'Getting started' do: [:flow |
	flow paragraph: [:p | p text: 'Open '; bold: 'Glamorous Toolkit'; text: ' and evaluate '; code: '3 + 4'; text: '.'].
	flow heading: 'Links' level: 2.
	flow paragraph: [:p | p link: 'the website' toUri: 'https://gtoolkit.com'; text: ' or '; link: 'the next chapter' toChapter: 2].
	flow code: 'a := 3 + 4.
a printString'.
	flow bulletList: [:list | list item: 'one'; item: 'two'; itemDo: [:item | item paragraph: [:p | p italic: 'three']]].
	flow table: [:table | table header: #('Name' 'Value'); row: #('a' '7')].
	flow figure: (GtPdfwRasterImage form: aForm) caption: 'A figure'.
	flow indented: [:inner | inner paragraph: [:p | p text: 'nested']]].
document chapter: 'Next' do: [:flow | flow paragraph: [:p | p italic: 'The end.']].
document pdfBytes
```

Paragraph builder: `text:`, `bold:`, `italic:`, `boldItalic:`, `code:`, `run:style:`, `link:toUri:`, `link:toDestination:`,
`link:toChapter:` (the chapter source's `destinationNameAt:`), `link:do:` (a link around the runs built in the block). Flow builder:
`paragraph:`, `heading:level:`, `headingDo:level:`, `code:` (a string, unstyled), `codeLines:` (an array of arrays of runs),
`bulletList:`, `numberedList:`, `numberedList:start:`, `quote:`, `table:`, `figure:caption:`, `figure:size:caption:`, `indented:`,
`placeholder:`, `pageBreak`, `anchor:`. List builder: `item:` (a string), `itemDo:` (a block receiving a flow builder). `chapter:do:`
evaluates its block at once: it is for documents that fit in memory; long documents give a chapter source (§W8.6).

### W8.3 Line breaking
- A paragraph's text is the concatenation of its runs. CR, LF and CR LF split it into **hard lines** (a line end at the very end of the
  paragraph adds no line; two line ends in a row make an empty line of the block's line height). Each hard line is cut into **pieces**
  after each space (U+0020; runs of several spaces stay in the piece before them); a piece may hold parts of several runs. A line takes
  pieces while their width, without the trailing spaces of the last piece, is ≤ the available width. A piece is too wide when its width
  without trailing spaces exceeds the available width: it starts a new line (unless the line holds nothing but leading spaces, then it
  continues that line) and is cut after the last character that fits (at least one
  character per line); the rest is a piece that starts the next line, which then takes further pieces as usual. Trailing spaces at a line
  end are not drawn and are not part of the line's text. A hard line keeps its leading spaces; a line that starts because the previous
  one was full drops them. No hyphenation, no justification.
- Tabs become one space in text and four in code. Other characters below U+0020 are dropped. A paragraph without text takes no space.
- Code block lines are never cut at spaces: a line wider than the block is cut after the last character that fits and continues on the
  next line, indented by the width of two spaces.
- A line's height is its block's line height (runs of another size do not change it). Its baseline is at `top + (height − maxSize) / 2
  + maxAscent` (the division first), where `maxSize` is the largest size on the line and `maxAscent` the largest `ascender × size / 1000` (the face's ascender in whole thousandths, §W7.2).
- A line gives, in this order: background fill commands (inline code: the fragment's width without trailing spaces × the line height),
  one text command per fragment (consecutive pieces of one run on the line), and one link command per contiguous link fragment (its width
  × the line height).

### W8.4 Pagination
- The **frame** is the page minus the margins; the **available width** is the frame width minus the indents in effect (nesting, lists,
  quotes, which add up).
- Blocks are placed top to bottom. Between two consecutive leaf blocks the gap is the largest of the space-after of every block ending
  there and the space-before of every block starting there; at the top of a frame there is no gap.
- A line fits when its bottom is at or above the frame bottom; spaces after need not fit.
- Lists, list items, quotes and indented blocks are containers, not units: their leaf blocks are placed one by one with their own rules.
  A list marker is drawn with its item's first line; a quote's bar spans the quote's part on each page.
- A paragraph splits between lines: as many lines as fit, keeping at least 2 lines on each side when it has 4 or more lines; with fewer,
  it moves whole to the next page unless it is at the top of a frame.
- A code block splits between any two lines; each part has its own background and padding, and a part fits when its last line plus the
  padding below it fits (at least one line per part).
- A heading stays with what follows: if the heading and the start of the next block do not fit, the heading moves to the next page,
  unless it is at the top of a frame. The start is: 2 lines of a paragraph (all its lines when it has fewer), of a list's first item or of
  a quote; padding plus 2 lines of a code block; the header and first row of a table; a whole figure with its caption or placeholder; for
  a heading, that heading and its own start; an anchor is skipped.
- A **table** takes the available width; its columns are equal (available width / column count); every cell edge is stroked 0.5 wide,
  gray 0.6, centred on the edge and not adding to sizes; cell text is left- and top-aligned inside a padding of 3; a row's height is its
  tallest cell (lines × 12 + 6); a missing cell is empty. A table splits between rows; each part holds the header row and at least one
  row; the header row is repeated at the top of each continuation. A table writes, row by row, its cell texts, then all its strokes. A row
  that does not fit in a frame (taller than it, or below a header that leaves no room for it) is placed alone and overflows, with the
  problem `GtPdfwOverfullBox`; a header taller than a frame overflows too, reported once.
- A **figure** has a natural size (an image: its pixel size × 0.75 points; a form: its bounds; a figure from an element: §W11.7) and is
  scaled down, never up, to at most the available width and 0.6 × the frame height, keeping its aspect ratio; it is centred; it and its
  caption never split and move together to the next page if they do not fit, unless at the top of a frame. A figure whose caption makes
  it taller than a frame overflows, with the problem `GtPdfwOverfullBox`.
- A **placeholder** never splits: it moves whole to the next page if it does not fit, unless at the top of a frame; one taller than a
  frame overflows, with the problem `GtPdfwOverfullBox`.
- A page break ends the page; with nothing placed on the page yet it does nothing.
- Every chapter starts a new page with its title. A chapter's destination top is the top of the frame of its first page; a heading's is
  the top of its first line; an anchor's is the page and top of the next block as placed (the frame top of the next page when nothing
  follows on its page).

### W8.5 Page templates
`GtPdfwPageTemplate a4`: A4, margins `566929/10000` on every side, so the frame is `4818898/10000` wide and `7285040/10000` high. Its `decorate:` answers
the decoration commands of a laid-out page, drawn before the content: a header with the chapter title (sansRegular 8.5, gray 0.4, cut to
the frame width after the last character that fits, with `…` (U+2026) when cut), left-aligned at the left margin, baseline at
`height − 34`, on every page of a chapter except its first; a footer with the page label (sansRegular 8.5, gray 0.4), centred, baseline
at 28. Table-of-contents pages have the footer only. `GtPdfwPageTemplate letter` is the same on Letter; `GtPdfwPlainTemplate` draws
nothing.

### W8.6 Flow documents stream chapter by chapter
`GtPdfwFlowDocument` has a style (default `GtPdfwStyle default`), a template (default `GtPdfwPageTemplate a4`), information, a
table-of-contents choice (§W8.7) and a chapter source:
`GtPdfwChapterSource` (abstract; `size`, `titleAt:`, `levelAt:` (default 1), `destinationNameAt:` (default `chapter-<index>`),
`chapterAt:` answering a newly built `GtPdfwChapter`). `GtPdfwListChapterSource` holds the chapters made with `chapter:do:`; the Lepiter
export has its own (§W11.2); `GtPdfwGeneratedChapterSource` (examples) generates chapters on demand.
`document commandSource` answers a new `GtPdfwLayoutCommandSource`: at the start the label, deferred-pages and information commands (§W8.7);
then it asks for chapter 1, lays it out into `GtPdfwLaidOutPage`s, answers their commands page by page (begin page, decorations, content,
end page; the outline and destination commands of the chapter and its headings at the place they belong), and builds chapter 2 only when
chapter 1's last command has been taken. It keeps no reference to a finished chapter, its blocks, laid-out pages or figures.
Each command source builds its chapters in a new run of the chapter source (`newRun`), which keeps what that build collects (for the
Lepiter export, a `GtPdfwLepiterChapterRun`: its problems, statistics and code appendix), so building a chapter never changes the
source; a source that keeps nothing between builds is its own run.
`document chapterAt: index` answers a flow document with that chapter alone (same style and template, no table of contents); links in
it to other chapters give `GtPdfwUndefinedDestination` problems, as expected.

### W8.7 Table of contents, outline and page labels
- With more than one chapter the document starts with a table of contents (`tableOfContents: false` turns it off). Its page count is
  computed before chapter 1 is laid out: with H the frame height and n the number of chapters, `e = ⌊H / 14⌋`, `e1 = ⌊(H − 40) / 14⌋`,
  `pages = 1 + ⌈max(0, n − e1) / e⌉` (A4: e = 52, e1 = 49). Each entry is one line: the title (sansRegular 10, indented 10 per level above
  1 (at most 6 levels), cut to fit with `…`), and the page label right-aligned at the frame's right edge with at least 12 between them;
  the whole line is a link to the chapter's destination. The deferred content (`GtPdfwTableOfContents`, an immutable value holding the
  chapters' titles, levels and destination names from the chapter source) gets each chapter's first page through the deferred context
  (`destinationPageIndexOf:`, `labelTextOfPageIndex:`, §W5.10). The table of contents has the template's page size.
- The document's commands start: `GtPdfwPageLabelCommand` (lower roman) · `GtPdfwDeferredPagesCommand` (the table of contents) ·
  `GtPdfwPageLabelCommand` (decimal) · `GtPdfwInformationCommand` (when the document has information) · chapter 1 … Without a table of
  contents there are no label commands (and so no `/PageLabels`), and the footer shows the page number.
- Destinations: a chapter's is its source's `destinationNameAt:`; every heading's (levels 2–6) is `<chapter destination>/<k>` for the
  k-th heading of the chapter.
- Outline: a chapter of level L is an item of level L; its headings of level 2 and 3 are items of level L + 1 and L + 2.

---

## W9. The two APIs at a glance

| | Drawing level | Flow level |
|---|---|---|
| Author writes | `GtPdfwScript` or a `GtPdfwPageSource`, with `GtPdfwPageBuilder` (§W6.5) | `GtPdfwFlowDocument` with `GtPdfwFlowBuilder` (§W8.2) or a chapter source |
| Before writing, explore | the commands | the chapters and their blocks, then the laid-out pages and their commands |
| Positions | given by the author, PDF coordinates (y up) | computed by the layout (top-down, converted) |
| Memory | a script: all its commands; a page source: one page | one chapter at a time |

Both produce commands; everything from §W6.3 on is shared. `aFlowDocument asScript` collects all its commands into a script (small
documents only).

---

## W10. Seeing how a PDF is written (phase W5)

### W10.1 Preview
`GtPdfwPagePreview` holds a page size and content commands; `GtPdfwPreviewTarget page: aPageSize` executes a script's or a record's content
commands into one. Page preview views build their preview from the current page record's content commands. `GtPdfwPagePreviewElement` (a
`BlElement`; height = width × page height / page width, default width 400; `pixelsPerPoint:` sets the scale) draws it on its Sparta canvas
(Sparta-Core API: `aCanvas path`, `moveTo:`, `lineTo:`, `curveVia:to:` (quadratic), `curveVia:and:to:` (cubic; note the end point comes
last there), `close`, `finish`; `aCanvas fill paint:; path:; draw`; `aCanvas stroke paint:; path:; width:; draw` with caps, joins and
dashes; `aCanvas transform by: [:t | …] during:`; `aCanvas clip by: aPath during:`): a white page; fills and strokes with their colours
and alpha; text as the glyph outlines of §W7.7, scaled by `size / unitsPerEm`, placed along the advances of §W7.3; raster images as their form
(JPEG images decoded with `ImageReadWriter formFromStream:`, a gray box when that fails), drawn under a local flip so they are upright;
forms by replaying their commands under their transform, clipped to their bounds; groups as transforms and clips. Everything is drawn
under one flip (y down) and a scale that fits the page into the element. Link rectangles and destination markers are an overlay that can
be toggled. A highlighted command has its `bounds` outlined in red under the transforms of the groups open at that point. The preview
never needs the PDF bytes; examples draw it headless with `Bloc preferableSpartaCanvas extent:` and `fullDrawOnSpartaCanvas:`.

### W10.2 The PDF of the current page
`anExecution currentPageExecution` answers a new, finished execution (memory sink, readable mode, `GtPdfwRecordAll`) of: a begin page
of the current page's size, the page's recorded content commands so far, one end group per open group, and an end page; its `bytes`
are the PDF of the current page. Outside a page it uses the last ended page; before the first page, or when the page is not recorded,
it answers a `GtPdfwNoPageExecution` (its view says why), which has no bytes: callers use `ifPageExecution: aBlock ifNone: aNoneBlock`.
The running execution is not changed. Font codes and object numbers differ from the real document's; the command records of the
running execution give the real bytes.

### W10.3 The command player
`GtPdfwPlayer on: aScript` (or a page source, or a flow document) materializes the commands **once** into a list (for a flow document,
`asScript` of it: so use it on a chapter, §W10.7, not on a whole book), with the problems found while they were made (for a flow
document, those of the layout and of the chapter source, §W6.6), and keeps its current execution (memory sink, readable mode,
`GtPdfwRecordAll`, PDF target) over that list; every execution of the list reports those problems with its own. Messages: `step`, `stepBack` (a new execution `runTo: nextIndex − 2`; nothing at
`nextIndex = 1`; after the end it goes back to the last command), `runToEndOfPage`, `runTo:`, `restart`, `execution`. Stepping back gives
exactly the earlier state, because the list and the writer are deterministic. The player has an `announcer` and announces
`GtPdfwPlayerStepped` after every change; its views are forward views to its current execution's views with `updateWhen: GtPdfwPlayerStepped
in: self announcer` (verify that forward views update; if not, the player's views are its own views over the current execution, and you log
the decision). Actions: Step, Back, End of page, Restart; `GtPdfw-Tools` adds Render with mutool (the current page's PDF through
`GtPdfiDocument bytes:name:backend:` with `GtPdfiMutoolBackend rasterScale: 1`, then its page's raster view; without mutool the action
says so) and Inspect PDF (§W10.4 on the current page's execution).

### W10.4 The inspector link (GtPdfw-Tools)
`GtPdfwInspection execution: aFinishedExecution` builds `GtPdfiDocument bytes: anExecution bytes name: 'GtPdfw' backend: GtPdfiNoBackend
new` (or a mutool backend when asked and available) and maps each `GtPdfiOperation` of a recorded page to the `GtPdfwCommandRecord` whose
byte interval contains the operation's range in the decoded content stream, and each operation of a form drawn on a recorded page to the
form record's command record. It answers, per command record, its operations, and per operation, its command record. Views: Commands
(index, command, operators written, operations found) and Pages (forward to the document's Pages view). `anExecution inspection` answers
it.

### W10.5 The debugger
**Design** (the standard GT debugger, one window, live). `anExecution debug` sets `GtPdfwHaltBeforeFirstCommand` and runs the execution
in a new process at the priority of the calling process minus 1 (`debug` answers the process). Before its first command the execution
signals `GtPdfwCommandHalt` (a subclass of `Halt`, so that GT captures it when stepping). The halt is signalled by a method of
`GtPdfwExecution` (the policy only answers whether to halt), so that the context the debugger selects first (the halt's
`signalerContext`) has the execution as its receiver; the halt knows its execution. The standard GT debugger opens, with the real stack
and its Into, Over and Through. Next to the stack it shows the `<gtContextView>` views of the selected context's receiver
(`GtAbstractExpandableDebuggerElement>>collectContextDebuggingViewsIn:`): `GtPdfwExecution`'s views Next command, Page preview (the next
command highlighted), Content bytes (the last command's bytes highlighted) and Graphics state carry both `<gtView>` and
`<gtContextView>` (one method each, the views of §W13). The halt has `<gtStackAction>` methods of the form `gtXFor: anAction inContext:
aPhlowActionContext` (the session is `aPhlowActionContext currentDebuggingSession`), which the debugger adds to its main toolbar
(`collectTargetDebuggingActions`; e.g. `ConnectionTimedOut>>gtZincActionContinueWaitingFor:inContext:`). They call the halt's
`nextCommandIn: aDebugSession` and `endOfPageIn: aDebugSession`:
- **Next command**: repeat `aDebugSession stepOver:` on the execution's `step`/`run` context until the execution's `nextIndex` has
  increased, then let the debugger update (the sends run at full speed; exceptions are still captured);
- **End of page**: the same until a `GtPdfwEndPageCommand` has been executed.
Run is the debugger's Resume. The views and actions apply only to sessions on a `GtPdfwCommandHalt`; an error raised inside an execution
opens the ordinary debugger, where the context views still show the execution's state.

**Probe first (milestone W5.1).** Before building anything else in W5, check this design against the image's GT debugger: that
`<gtContextView>` views of a context's receiver show next to the stack, that `<gtStackAction>` methods of the halt appear, and that
repeated `stepOver:` reaches the next command and refreshes the views. If it cannot be built as described, stop and ask (§C0.3) with what
you found.

**Example without a window.** `anExecution runHalting` runs in the current process with the halt policy; the example catches the halt with
`on: GtPdfwCommandHalt do:`, builds a debug session for it (`GtDebugSession forExceptionFromExampleFor: aHalt`), checks that the
execution answers its `<gtContextView>` views and the halt its `<gtStackAction>` actions, sends `aHalt nextCommandIn: aSession` and
checks that `nextIndex` increased, then drops the session **without terminating it** (terminating a session made by
`forExceptionFromExampleFor:` runs the ensure blocks of the copied stack, which belong to the running example; see
`GtDebuggerSessionForTestsExamples>>testExplicitSessionTerminationNotNeeded`), and answers the execution.

### W10.6 What stays in memory while writing
Per document: the file writer's offsets, MD5s and kinds (§W4.3); page references; per font resource the codes (glyph, text, first command
index); image identities and form and ExtGState references; destinations (name → page reference, top) and the set of names links
referred to; outline items (title, destination name, level); page labels; problems (with origin summaries). Per open page: its content
bytes, resource names and link annotations. Per chapter being laid out: its blocks, figures and laid-out pages. Records belong to the
execution and only exist for recorded pages. Nothing else grows with the document. `aDocumentWriter retainedState` answers a
`GtPdfwRetainedState` with the count of each kind above.

### W10.7 Stepping a whole book
A book is stepped chapter by chapter: `GtPdfwPlayer on: (aFlowDocument chapterAt: n)` materializes that chapter alone (its figures are
built once), so stepping does not depend on the size of the book. To see how chapter n was written inside the real file, export with
`GtPdfwRecordPages pages: anInterval`: the result keeps those page records with the real bytes, codes and object numbers, and the
inspection (§W10.4) maps them into the real file. Phase W9 measures both (§W15.9).

---

## W11. Lepiter export (phases W7, W8)

### W11.1 Entry points and settings
`GtPdfwLepiterExport` (package `GtPdfw-Lepiter`): `page: aLePage` (one chapter), `pages: aCollection title: aString` (one chapter per
page, in the given order, the title is the document's), `database: aLeDatabase` (§W11.2). Settings, each with its default:
- `style:` and `template:` (§W8);
- `mode:` — `GtPdfwCompactMode new` (§W4.4); a mode with options writes the export with them, e.g. as PDF/A-2b (§W5.11);
- `figures:` — `GtPdfwVectorFigures new` (phase W7 used `GtPdfwRasterFigures new`, which stays available), or `GtPdfwNoFigures new`
  (placeholders `Figure not exported`); examples always set it explicitly;
- `figureCache:` — `GtPdfwNoFigureCache new` or `GtPdfwFigureCache directory: aFileReference`;
- `publicBaseUrl:` — a URL string, or an empty string for none (the default, §W11.5); `publicUrl:` takes the policy itself, a
  `GtPdfwPublicUrl` or `GtPdfwNoPublicUrl new`;
- `codeAppendix:` — true for `page:` and `pages:title:`, false for `database:`; the appendix is written only when an annotation of the export names code that exists: `wantsCodeAppendix` answers the setting, `hasCodeAppendix` whether the export has the appendix (§W11.6), as `GtPdfwFlowDocument` has `tableOfContents:` and `hasTableOfContents`;
- `skippedExamples:` — `'Class>>selector'` strings never executed (their figures and labels are placeholders);
- `skippedSnippets:` — snippet uid strings whose figures are the placeholder `Figure skipped`;
- `figureLog:` — `GtPdfwNoFigureLog new`, or `GtPdfwFigureLog file: aFileReference`, which appends a line with the snippet uid (and the
  example, if any) before each figure is built and before each labelled example runs;
- `measuringMemory:` — false (§W11.9);
- `recording:` — `GtPdfwNoRecording new`.
With `GtPdfwNoFigures`, labelled `{{gtExample:}}` annotations are not run either: they show the raw label.
`flowDocument` answers the `GtPdfwFlowDocument`, with a table of contents only when the export has more than one page (the code appendix does not count, §W11.6); `exportToBytes` and `exportTo:` answer a `GtPdfwLepiterExportResult` (§W11.9).

### W11.2 Chapters and their order
`GtPdfwLepiterChapterSource` holds the ordered pages and builds a chapter only when asked (§W8.6):
- `page:` and `pages:title:`: the given pages, level 1.
- `database:`: when `tableOfContentsNodes` is not empty, walk it depth first, skipping every `LeTableOfContentsRestNode` and its
  children; each node's page becomes a chapter whose level is the node's depth (1 for a root); then every page of the database not
  reached, sorted by title by code point, at level 1. Without a table of contents: all pages sorted by title, level 1. A page appears
  once (its first occurrence).
- A chapter's title is the page title; its destination name is `page-` followed by `aPage uid asString`.

### W11.3 Origins
Every block made from a snippet has a `GtPdfwLepiterSnippetOrigin` (snippet, page) as its origin; its summary holds the snippet uid,
page uid and page title, and its views spawn the snippet and the page. A command made from the block has a `GtPdfwBlockOrigin`, which
asks the snippet origin for its description (page title and snippet uid, then the block's line), its summary and the snippet and page
entries of its chain. So from any command of a player or of a recorded page the chain command → block → snippet → page is one click each.

### W11.4 Mapping (exact)
**Snippets** are visited with Lepiter's visitor (`aSnippet acceptVisitor:`). The export's visitor implements every visitor method of the
table itself and never calls the inherited ones (they visit children and links); it visits children itself, as said below the table. The
visitor methods decide:

| Visitor method (snippet) | Blocks |
|---|---|
| `visitTextSnippet:` (`LeTextSnippet`, and `LeCommentSnippet`, which dispatches there) | the text's blocks, below |
| `visitBlockQuoteSnippet:` | a quote of the text's blocks |
| `visitPharoSnippet:` | a highlighted code block (§W11.6) |
| `visitPharoLinkSnippet:`, `visitGemStoneSnippet:`, `visitPythonSnippet:`, `visitJavaScriptSnippet:`, `visitTextualSnippet:` (shell scripts and other textual snippets) | a plain code block of its `contentAsString` |
| `visitUnknownSnippet:` | a placeholder `Not exported: unknown snippet`, problem `GtPdfwUnsupportedSnippet` |
| `visitExampleSnippet:` | a code block of the example method's source, highlighted as a method, when `noCode` is false and `codeExpanded` is true; independently, a figure of the preview (§W11.7) when `previewExpanded` or `noCode` is true; code first |
| `visitElementSnippet:` | a plain code block of its code when `codeVisible`; then a figure of its element; a slideshow (its display element `isKindOf: GtPresenterSlideShowElement`) gives one figure per slide of `displayElement slideShowViewModel slideShow slides slides`, each from `aSlide asElement`, height `elementHeight`, captioned `Slide k of n` (a slideshow without slides: one figure of its element) |
| `visitPictureSnippet:` | a figure of the picture (§W11.7), captioned with `caption` when it has one; a missing file: placeholder `Figure failed: file not found` and `GtPdfwFigureFailed` |
| `visitWardleyMapSnippet:` | a figure of its element |
| `visitYoutubeReferenceSnippet:` | a placeholder `Video:` and a link run to its URL |
| `visitChangesSnippet:` | a placeholder `Changes: <file name>` |
| any other (`visitSnippet:`) | a placeholder `Not exported: <snippet class name>`, problem `GtPdfwUnsupportedSnippet` |

Visitor methods not in the table are inherited from `TLeModelVisitor` (the export's visitor uses that trait) and end in a row of the
table (e.g. `visitPharoRewriteSnippet:`, `visitGQLSnippet:`, `visitWordSnippet:` → `visitSnippet:`, a placeholder;
`visitSlideshowSnippet:` → `visitTextualSnippet:`, a code block). Its abstract superclass `GtPdfwLepiterModelVisitor`, which the code-reference scan (§W11.6) shares, implements `visitGitHubSnippet:`,
`visitGitHubIssueSnippet:` and `visitGitHubTagSnippet:`, which the trait lacks, as the last row. Children of a snippet follow it inside `GtPdfwIndentBlock`s, one level
per depth, at most 5 (deeper ones stay at 5).

**Text into blocks.** Read the AST (`aLeTextSnippet ast`, `LeContentNode` subclasses), never the styled text; Lepiter parses a block quote (and a new text snippet) only in a database, so a snippet without AST is parsed with `LeParser parseWithErrors:`, as Lepiter parses it. Split its parts into lines
at end-of-line text nodes, as `LeHtmlTextSnippetVisitor>>textLinesIn:` does. A `LeHeaderNode`, `LeCodeBlockNode` or `LeTableNode` is a block
of its own and ends the current block. Classify each other line with `LeHtmlTextLine class>>nodes:eol:` (its `kind`: quote `>`, bullet
`- `, numbered `N. `, else plain). Consecutive lines of one kind form one block: plain lines one paragraph, their lines separated by line
ends (§W8.3); bullet and numbered lines one list (a numbered list starts at the number of its first line); quote lines one quote. An empty
line ends the paragraph. No nested lists.

| Node | Runs or blocks |
|---|---|
| `LeTextNode` | text run (body) |
| `LeBoldNode`, `LeItalicNode` (nested: bold italic) | bold / italic run |
| `LeInlineCodeNode` | inline code run |
| `LeHeaderNode` (`headerLevel` n) | heading of level n + 1 (at most 6) |
| `LeCodeBlockNode` | code block. Language: the `language` token's value without a leading `language=`, in lower case; absent → plain. `pharo`, `smalltalk`, `st` → highlighted as a snippet; `smalltalk-method` → highlighted as a method; others plain. The code is the `code` token's value without its first and last line end |
| `LeExternalLabelUrlLinkNode` | link run (URI) with the label |
| `LeExternalUrlLinkNode` | link run (URI) with the URL as text |
| `LeExternalImageLinkNode` | a figure of the image (§W11.7) after the block |
| `LeDoubleBracketLinkNode` (`linkUID` is the title), `LePageAnnotationNode` (`pageName`, `dbUuidString`, label) | page link (§W11.5) |
| `LeTableNode` | table; `header` is the header row when present |
| `LeClassAnnotationNode` | inline code run: the label (below), else the class name; a code-appendix link when the appendix is on; with `expanded`, a highlighted code block of `definitionString` after the block |
| `LeMethodAnnotationNode` | inline code run: the label, else `Class>>selector`; appendix link; with `expanded`, a highlighted method code block of its source after the block |
| `LeExampleAnnotationNode` | with a label: the example's value (below) as a text run; with `previewExpanded`: a figure of its preview after the block; otherwise an inline code run `Class>>selector` with an appendix link |
| `LePackageAnnotationNode`, `LePragmaAnnotationNode` | inline code run: the label, else the name (a package that does not exist: below) |
| `LeSymbolAnnotationNode` | inline code run: the name |
| `LeTodoAnnotationNode` | italic text run: its label, else its source |
| any other annotation (also a `SmaCCErrorNode`) | inline code run of its source, problem `GtPdfwUnsupportedAnnotation` |

**Labels.** A label argument starting with `#` names a selector: the label is `labelNode labelFor: anObject` (the referenced class, or
`CompiledMethod`), as GT shows it. For an example annotation with a label, the example is run (unless skipped) and the label is
`labelFor:` of its return value; when it fails or is skipped, the raw label with the problem `GtPdfwFigureFailed` or none for skipped.
A class, method or package that does not exist gives its inline code run with the raw label (else the name) and without appendix link,
and the problem `GtPdfwUnresolvedCodeReference`; an expanded one then has no code block.

### W11.5 Links
A page link is resolved by title (`linkUID`, `pageName`) in the database named by `db=` when given and loaded, otherwise in the database of
the snippet's page.
- A page of the export: a link run to its chapter's destination (`page-<uid>`).
- A page that exists but is not exported: with a public base URL and a page of the database of an exported page, a link run to `<base URL><file
  name>`, the file name being the one `LeExportPageLinksBuilder` gives the page when built with that database (`index` for its main page,
  otherwise the title made file-safe, `-` and the uid in base 36), followed by the text ` ↗` (U+2197) in monoRegular; otherwise the label in
  the style's `unresolvedLinkColor` (gray 0.4) and the problem `GtPdfwPageNotExported`.
- A link that resolves to no page (a missing page, or `db=` naming a database not loaded): the label in `unresolvedLinkColor`, problem
  `GtPdfwUnresolvedPageLink`.

### W11.6 Code
**Highlighting.** Pharo code is styled headless with `GtPharoStyler new coderViewModel: (GtPharoSnippetCoder forSource: aString)
asCoderViewModel; style: aString asRopedText`, method sources with `GtPharoMethodCoder forMethod: aCompiledMethod` the same way; the styled
text is read span by span (`aText iterator`, `nextSpan`). Kept: the foreground colour (`aBlThemeableColor blocResolveColorForTheme:
BrGlamorousLightTheme new`, so the user's theme does not matter), weight (≥ 600 → bold) and emphasis (italic); faces monoRegular, monoBold,
monoItalic, monoBoldItalic. Everything else is ignored. A styler error gives a plain code block (no problem).

**Code appendix** (`codeAppendix: true`). When an annotation of the export names a class or method that exists (`GtPdfwLepiterCodeReferenceScan` visits the text and block-quote snippets of the pages before anything is built; it and the annotation visitor ask one `GtPdfwLepiterAppendixLinkRule` which annotation links to the appendix, so the appendix exists exactly when a run links to it), a last chapter "Code references" (level 1, destination `code-references`) with one entry per
distinct class or method that an annotation of the export names and that exists, in the order first referenced: an anchor
(destination `code/<Class>>selector>` or `code/<Class>`), a heading of level 2 (`Class>>selector` or the class name, with the usual
heading destination, §W8.7) and a highlighted code block (the method source; for a class its `definitionString` then its comment as a
paragraph). The annotation's run links to its entry's anchor.

**What is left out.** An export has a table of contents only when it has more than one page, and a code appendix only when the appendix has an entry; the export of a single page without code references is one chapter, with neither.

### W11.7 Figures
A figure is built when its chapter is built (§W8.6) and dropped with it. `GtPdfwElementFigureBuilder element: anElement width: aNumber policy:
aFigurePolicy` (package `GtPdfw-Bloc`) settles and draws the element and answers a `GtPdfwFigureResult`: a `GtPdfwFigure` (an image or
a form, its natural size, its problems) or a `GtPdfwFailedFigure`; the Lepiter export uses it for every element. Its natural size is the element's bounds after settling (as `BlExporter>>computeBounds`,
effects included) in logical pixels, × (frame width / 600) points; then §W8.4 scales it to the available width.
- **Elements**: an element snippet's display element (`(LeExportUtility newSnippetElementFor: aSnippet) snippetElement displayElement`,
  removed from its parent; when `snippetElement exception` is not nil, the figure failed); an example preview by running the example
  (`aSnippet referencedExample compiledMethod gtExample asExampleWithResult returnValue`) and building `GtPhlowView empty on: result perform:
  previewShowSelector` (default `#gtViewsFor:`) with `asElementDo:`, as `LeExampleToPngExporter` does (a preview selector with two
  arguments fails); annotation previews the same way with the annotation's settings. Width 600 logical pixels; height `elementHeight` /
  `previewHeight` (default 300).
- **Settling**: in a `BlScripter` (`maxPulseElapsedTime: 60 seconds`; space extent width × height; `set element:`; `play`); a
  `BlDevScripterPulseTimeoutError` is the problem `GtPdfwFigureTimeout`, and the figure is used as it is.
- **Raster** (`GtPdfwRasterFigures`, package `GtPdfw-Bloc`, phase W7): `Bloc preferableSpartaCanvas extent: (bounds extent * 2) ceiling`,
  filled white, the element drawn with `fullDrawOnSpartaCanvas:` under a scale of 2 and a translation by the bounds' origin, `snapshot`,
  `SkiaImage>>data asByteArray` in the colour type its `imageInfo` gives, converted to RGB samples, into `GtPdfwRasterImage rgb:width:height:
  identity:` (opaque, no soft mask; identity = the cache key).
- **Pictures**: the attachment through `aSnippet urlStringUtility` (`isFile`, `asFileReference`, as `LeExportPictureResourceBuilder` does):
  PNG and JPEG become images (natural size: pixels × 0.75 points); other formats the problem `GtPdfwUnsupportedImageFormat` and a
  placeholder; a URL that is not a file a placeholder with the URL as a link (the exporter downloads nothing).
- **Failures**: an error while building, settling or drawing gives a `GtPdfwFailedFigure`, written as the placeholder
  `Figure failed: <description>`, with `GtPdfwFigureFailed`; `GtPdfwNoFigures` asked for a figure directly answers a failed figure with
  the reason `figures are not exported` (in an export it gives `Figure not exported` without building anything); a skipped example gives
  `Figure skipped` without running anything.
- **Cache** (`GtPdfwFigureCache directory:`): a finished figure (raster: width, height, samples; vector: the form's commands without
  their origins, faces by family, weight and style, written with STON — only the shared faces of `GtPdfwFonts`, since reading answers the shared face;
  storing another face raises `GtPdfwWriterError`; on reading, the commands get the figure's origin) and its problems
  (with their summaries) are stored under the MD5 of: the snippet uid; for an annotation preview its
  source and position; the code (the snippet's code, or the example method's source); the settings; the figure policy class name; the scale.
  A cached figure brings back its problems. Failed and timed-out figures are not cached.

### W11.8 Vector figures (phase W8, package `GtPdfw-Bloc`)
`GtPdfwSpartaCanvas`, a subclass of the abstract `SpartaCanvas`, whose painters, clipper, transformation builder, layer builder, path
builder, shape factory and paint provider subclass the abstract Sparta-Core classes, records an element's drawing into a `GtPdfwForm`:
- the element is drawn in logical pixels, y down; the form's transform flips and scales it to points (frame width / 600);
- Sparta's transformation pushes and clip pushes become nested groups (a clip push opens a group with its clip; a transformation push a
  group with its matrix; pops close them in order);
- solid fills and strokes (rectangles, rounded rectangles, circles, ellipses, lines and paths; arcs converted to cubic curves) become fill
  and stroke commands with their colour and alpha; Forms and Skia images become raster images;
- text runs (`SkiaTextRun`: `glyphs`, a `ByteArray` of 16-bit little-endian glyph ids; `font typeface familyName`, `fontStyle weight`,
  `isItalic`, `font size`) become text commands with `GtPdfwGlyphRun glyphs:face:size:` (texts from the face's cmap, §W7.2) at the run's
  baseline. The face: among the GT faces of the run's family and style, the one whose glyph-run width for the run's glyphs at the run's
  size equals the run's `advance` within 0.01 point, the nearest weight to the reported one when several do (Skia may report a weight
  other than the file's); when none does, the figure falls back to raster;
- anything else — a text run whose family is not a GT font, a text run with glyph 0 (a character the font has no glyph for: the figure could only show
  `.notdef`, without a character to report), an editor paragraph (`SkiaParagraph>>paintOn:at:` asks for the native
  `surfaceCanvas`), a box shadow, a gradient, a filter, a translucent layer, a non-solid paint, an SVG element — makes the whole figure a
  raster figure instead, with the problem `GtPdfwFigureRasterFallback` naming the first such feature.
Milestone W8.1 re-probes the Sparta protocol GT sends (start from `spec/writer/SPARTA-PROBE.md`; probe with a logging canvas, not with
method wrappers on Sparta classes). Elements in examples set `fontName: 'Source Sans Pro'` (the default family is a system font).

### W11.9 The export result
`GtPdfwLepiterExportResult`: the bytes or the file, the execution (its `records` when recording), pages written, size, chapters (Lepiter
page → level, first and last PDF page), figures (per kind: count, raster, vector, failed, skipped, cached, and the time spent), links
(internal, public, appendix, unresolved), problems, total time, the retained state at the end (§W10.6), and the memory statistics of §W15.9
when asked for (`measuringMemory: true`).

---

## W12. Problems

`GtPdfwProblem` (abstract): `description` (one sentence with the facts, e.g. `No glyph for U+01F600 in SourceSansPro-Regular (3 times)`; a
code point is `U+` and four hex digits, six outside the Basic Multilingual Plane),
`subject` (the value that identifies it) and an origin summary. The document writer keeps one problem per identifying key and counts
repeats: the key is the kind and the subject, for a failed figure also the reason, for a raster fallback also the feature.

| Problem | Subject | Raised when |
|---|---|---|
| `GtPdfwMissingGlyph` | face, character | a character has no glyph and the face's missing-glyph policy records it (§W7.3) |
| `GtPdfwNestingTooDeep` | the depth | graphics states nest deeper than the conformance allows (§W5.11) |
| `GtPdfwDuplicateDestination` | name | a destination is defined twice (§W5.6) |
| `GtPdfwUndefinedDestination` | name | a link or an outline item names a destination never defined (§W5.6) |
| `GtPdfwOverfullBox` | the block summary | a box that never splits does not fit in a frame: a placeholder, a figure with its caption, a table row or a table header (§W8.4) |
| `GtPdfwPageNotExported`, `GtPdfwUnresolvedPageLink` | the link's title and database | §W11.5 |
| `GtPdfwUnresolvedCodeReference` | the class, method or package name | an annotation names a class, method or package that does not exist (§W11.4) |
| `GtPdfwUnsupportedSnippet`, `GtPdfwUnsupportedAnnotation` | the class name / the annotation source | §W11.4 |
| `GtPdfwUnsupportedImageFormat` | the file name | §W11.7 |
| `GtPdfwFigureFailed`, `GtPdfwFigureTimeout`, `GtPdfwFigureRasterFallback` | the snippet uid | §W11.7, §W11.8 |

Errors (`GtPdfwWriterError`, `GtPdfwCommandError`, `GtPdfwUnsupportedFontError`, `GtPdfwUnsupportedImageError`) are for misuse, broken
invariants and input files the writer cannot use; they stop the execution.

---

## W13. Views

All rules of §C3 apply. Each class has these views by the end of the phase given; the Preview, Page preview and Drawing views of classes
of W2–W4 are added in W5.

| Object (phase) | Views |
|---|---|
| `GtPdfwValue`, `GtPdfwIndirectObject`, `GtPdfwStream` (W1) | PDF (the serialized bytes as text; binary streams as hex); Tree (arrays and dictionaries) |
| `GtPdfwFileWriter` (W1) | Objects (number, offset, kind, size = next offset − offset) |
| `GtPdfwDocumentWriter` (W1; each view from the phase of its concept) | Summary; Pages; Fonts (W3); Images and forms (W4); Destinations, Outline (W4); Problems; Retained state |
| `GtPdfwScript`, `GtPdfwPageSource` (W2) | Commands (index, command, description, origin; items spawn a `GtPdfwScriptEntry` of the script and the index); Preview (W5) |
| `GtPdfwScriptEntry` (W2) | Description; Preview (W5: the page up to and including the command, highlighted; for a command before the first page or between two pages, a `GtPdfwNoPagePreview` that says so) |
| `GtPdfwCommand` (every class, W2–W4) | Description; Origin (forward to the origin) |
| `GtPdfwPath` (W2) | Segments; Drawing (W5) |
| `GtPdfwExecution` (W2) | Commands (the current page's records: index, command, bytes, operators; then next, and pending from the source); Next command (§W10.5); Content bytes (the current page's decoded content so far, last command's bytes highlighted); Graphics state; Objects written; Problems; Page preview (W5) |
| `GtPdfwPageRecord`, `GtPdfwCommandRecord`, `GtPdfwFormRecord` (W2, W4) | Commands; Bytes (the content with the interval highlighted); Operators; Preview (W5) |
| `GtPdfwTrueTypeFile`, `GtPdfwFontFace` (W3) | Summary (names, units per em, glyphs, metrics, fsType; for faces also the three settings of §W7.2); Tables (tag, offset, length, checksum); Character map (code point, character, glyph, advance); Glyphs (outlines in a grid) |
| `GtPdfwGlyphRun` (W3) | Glyphs (character, code point, glyph, advance); Drawing (W5) |
| `GtPdfwFontResource` (W3) | Codes (code, glyph, text, width, first command index); Subset (tables and sizes, once built) |
| `GtPdfwImage`, `GtPdfwForm` (W4) | Picture (forms: W5; a form without width or height shows a `GtPdfwNoPagePreview` that says so); Summary (size, components, filter, bytes); Commands (forms) |
| `GtPdfwPagePreview`, `GtPdfwPlayer` (W5) | Preview; the player: Commands, Page preview, Content bytes, Graphics state, Objects written (forward to its execution) |
| `GtPdfwInspection` (W5, Tools) | Commands (command, operators, operations); Pages (forward to the document) |
| `GtPdfwFlowDocument`, `GtPdfwChapterSource` (W6) | Chapters (index, level, title, destination); Style; Template (the flow document: forward to its template's Values) |
| `GtPdfwChapter`, blocks (W6) | Blocks (tree); Laid out (the chapter's laid-out pages, each a preview with block boxes); Origin |
| `GtPdfwLaidOutPage` (W6) | Preview with boxes (block, line); Boxes (block, line, rectangle) |
| `GtPdfwStyle`, `GtPdfwPageTemplate` (W6) | Values (every number of §W8.1 / §W8.5) |
| `GtPdfwLepiterExport` (W7) | Chapters (page, level, title — before anything is built); Settings |
| `GtPdfwLepiterExportResult` (W7) | Summary; Chapters (page, level, first and last PDF page); Figures; Links; Problems |
| `GtPdfwOriginSummary` (W2) | Description |
| `GtPdfwLepiterSnippetOrigin`, `GtPdfwLepiterOriginSummary` (W7) | Snippet (forward to the snippet's own view; the summary looks the snippet up by uid in the registered databases); Page |
| `GtPdfwFigureCache` (W7) | Entries (key, kind, size, problems) |
| `GtPdfwProblem` (W2) | Description; Subject; Origin |
| `GtPdfwRetainedState` (W1) | Counts (kind, count) |
| `GtPdfwWriteMode` | Settings (mode, deflater, header version, `/ID` rule, conformance) |
| `GtPdfwSrgbProfile` | Summary (size, tags and their sizes) |

---

## W14. Examples

### W14.1 Classes and style
All rules of §C4 apply. Package `GtPdfw-Examples`: `GtPdfwValueExamples` (W1), `GtPdfwFileWriterExamples` (W1), `GtPdfwDrawingExamples`
(W2), `GtPdfwExecutionExamples` (W2, W5), `GtPdfwFontExamples` (W3), `GtPdfwTextExamples` (W3), `GtPdfwImageExamples` (W4),
`GtPdfwNavigationExamples` (W4), `GtPdfwPlayerExamples` (W5), `GtPdfwLayoutExamples` (W6), `GtPdfwFlowExamples` (W6),
`GtPdfwLepiterExamples` (W7), `GtPdfwFigureExamples` (W7, W8), `GtPdfwBookExamples` (W9), `GtPdfwConformanceExamples` (PDF/A-2b,
§W5.11), `GtPdfwViewsExamples` (every phase, §C4.3).

### W14.2 The oracle
`GtPdfwOracle` (package `GtPdfw-Examples`) checks written bytes with Part A. `GtPdfwOracle check: aByteArray pageCount: n` runs checks 1
and 2; `GtPdfwOracle check: aFinishedExecution` runs checks 1–4 on the execution's `bytes`, with its `pageCount` and records;
`checkWithMutool:` adds check 5, and `checkWithMutool: anExecution pages: anInterval` runs check 5 on those pages only. Checks 1–4 need no
mutool and are fast; check 5 is used by a few examples per phase (the "mutool examples", §C5.3). It answers a `GtPdfwOracleResult`
(views Checks and Mismatches) whose `isSuccess` holds when:
1. `GtPdfiDocument bytes: aByteArray name: 'GtPdfw' backend: GtPdfiNoBackend new` has no findings (Part A keeps the data of an image
   filter such as `/DCTDecode` encoded, without a finding);
2. its page count is n;
3. on every recorded page, the operator names of its operations (`page operations collect: [:each | each name]`) equal the concatenation
   of the `operators` of its command records; the same for every form drawn on it, against the form record;
4. for every text-showing operation on a recorded page or its forms, the texts of its codes (for each of `shownStrings`, the codes of
   `stateBefore font codespace codesOf:`, each through `font textMap textOf:`) equal, in order, the texts of the glyph-run entries of the
   command record that contains the operation (§W10.4's rule);
5. when mutool is available (`(GtPdfiMutoolBackend rasterScale: 0) isAvailable`): the document read with that backend is not repaired
   (`backendRepaired`), its dump has no stderr lines, it has no findings beyond those of check 1, and every source rendering of every page
   has no unattributed units. Without mutool check 5 answers "not run" and does not fail.
When no page is recorded (`GtPdfwNoRecording`), checks 3 and 4 answer "not run" and do not fail. Each check that runs is reported, with the bytes it checked, to the current value of `GtPdfwCurrentFileRecorder` (§W3.2), which credits the whole file: checks 3 and 4 only when every page is recorded, and check 5 only when it covers every page.
Every example that writes a PDF passes checks 1–4, then answers the object it is about: `GtPdfwOracle assertedCheckOf: aFinishedExecution` runs checks 1–4 and fails the example with the mismatches, `assertedCheckWithMutoolOf:` does the same with check 5, and `check: aByteArray pageCount: n records: aCollection` checks bytes against records that may come from another document (the examples of what checks 3 and 4 reject). **Geometry check** (`GtPdfw-Tools`, from W5 on,
in a few mutool examples): the pages are `GtPdfwPageSize width: 320 height: 320`; the preview is drawn on a canvas of `320 @ 320`
(`pixelsPerPoint: 1`), the PDF is rasterized with `GtPdfiMutoolBackend rasterScale: 1` (320 × 320 pixels); both rasters are cut into cells
of 16 × 16 pixels (the cell layout of `GtPdfiPixelDiff`), each cell reduced to the mean of each channel, and a cell differs when a
channel mean differs by more than 24/255. The example pages are made of fills whose edges lie on multiples of 16 points and of text no
larger than one cell row; no cell may differ. Without mutool, "not run".

**Written files.** The examples check a written file through one helper, `GtPdfwWrittenFile of: anExecution` (or `ofDocumentWriter:`): `assertSize:md5:id:`, `assertSize:md5:id:startxref:` (also the exact trailer of a document without information: `/Size`, `/Root 1 0 R`, `/ID`, `startxref`), `assertWrites:` (`{number. kind}` in writing order), `assertObjects:` (`{number. kind. offset. object MD5}`), `assertObject:md5:`, `bytesOfObject:` and `textOfObject:` (an object from its number to the LF after `endobj`, as a ByteArray or a String), and `GtPdfwWrittenFile md5Of:` (upper-case hex, as in `EXPECTED-FACTS.md`).

### W14.3 Facts
- **W1–W6**: `spec/writer/EXPECTED-FACTS.md` gives them, computed by `spec/writer/check/ref_writer.py` from the rules of this document.
  Compressed bytes depend on the Flate implementation (`ZLibWriteStream` writes `78 5E…`, Python's zlib `78 9C…`), so whole-file bytes and
  `/ID`s are given only for documents without compressed streams; other facts are on decoded data. The file gives: the values of §W4.2;
  the empty-page document (bytes and `/ID`); the same document written twice; a two-page tree; the content stream of a page with each
  content command alone; the **shapes** page (a script of W2 commands only, defined in the file) with its command records; the state
  tracker's facts (two fills of one colour write one `rg`; a fill inside a group with another colour, then a fill after the group with the
  first colour, writes no `rg` for the last fill, because `Q` restored it); the faces' facts for sansRegular, sansItalic, sansBold,
  sansBoldItalic, monoRegular and monoBold (PostScript names, glyph counts, the glyphs of `Hello, World`); codes in first-use order for
  `Hello, World`; the subset of `Hello, World` (its tables, glyph count 10, size, MD5 of the uncompressed bytes, tag); `Ä` (composite,
  glyph 58 in those faces) closing over its components; the ToUnicode CMap of `Hello`; a three-level outline with its `/Count`s; page
  labels i, ii, 1, 2; a 1×1 JPEG and its image dictionary; the line breaks of fixed paragraphs at fixed widths; table-of-contents page
  counts. Each example asserts exactly those values; the facts of the bullets below are asserted from the rules.
- **Errors**: a reserved number left unwritten and a number written twice raise `GtPdfwWriterError`; a content command outside a page and
  an unbalanced group raise `GtPdfwCommandError`.
- **W4**: an RGBA form gives a soft mask, an opaque one none; a JPEG (the 1×1 JPEG whose bytes the facts file gives) passes through with
  the same bytes; the same image drawn on two pages is one object; a form used twice is one object; deferred pages whose content names
  the labels of later pages.
- **W2** (from the rules): links to a defined destination, to a URI with a non-ASCII character (percent-encoded) and to an undefined
  destination (problem).
- **W5**: the preview element of the shapes page draws headless without error and has the page's ratio; stepping the shapes page to k and
  back once gives records equal, by index, description, byte interval, operators and object numbers, to those of `runTo: k − 1`;
  the PDF of the current page (`currentPageExecution`) passes the oracle after every step from the first begin page on; the inspection maps every operation of the
  shapes page to its command; the debugger example of §W10.5; one geometry-check example (§W14.2).
- **W6**: one example per pagination rule of §W8.4 (split with 2/2 lines, heading with next, code split, table split with header
  repeated, figure moved, overfull row, overfull placeholder, page break at the top of a frame); a three-chapter document's table of contents, outline and labels;
  **streaming**: a `GtPdfwGeneratedChapterSource` of 50 chapters of 2 pages each, written with `GtPdfwNoRecording`: `retainedState` grows
  by one page reference per page, one destination per chapter and per heading, one outline item per chapter and per heading of level
  2–3, nothing else (a smaller variant of 5 chapters, `streamingFiveChapters`, is fast enough for documentation), and
  after `Smalltalk garbageCollect` no chapter built before the current one is alive (the source keeps a weak collection of the chapters it
  built).
- **W7** (facts added by W7 to `EXPECTED-FACTS.md`, checked independently): the fixture database of §W14.4 exported with raster figures:
  its chapters, blocks per snippet, links, problems and appendix exactly; a highlighted Pharo snippet in which `self` and a literal have
  colours other than black; a raster figure of a 200×100 element with a red background (`Color red`) is 400×200 pixels, red at the centre,
  and its natural size is 200 × frame width / 600 points wide.
- **W8**: vector figures of a `BlTextElement` (text commands whose glyph ids equal those of `(GtPdfwFonts sansRegular) glyphRunFor:`), of
  nested transformed and clipped elements (groups), of a translucent fill (a graphics state), and of an element with a shadow (raster
  fallback and its problem); the oracle passes on each, including check 4 inside the forms.
- **W9**: `GtPdfwBookExamples` exports, with `GtPdfwNoFigures`, the first 20 pages of the Glamorous Toolkit Book in table-of-contents
  order that have at least one text snippet and no more than 40 snippets (record the titles found), within 30 s, and asserts its pages
  and chapters. The numbers of links and figures change with the version of the book, so it asserts only that every figure is skipped
  and that every link to a page not exported is counted as a problem.
  The whole book is exported by phase W9 (§W15.9), not by an example.

### W14.4 Lepiter fixtures
`GtPdfwLepiterFixtures` (package `GtPdfw-Examples`) builds, in memory (`LeDatabase new`, pages, snippets), a database with: one page per row
of the two mapping tables of §W11.4 that plain GT can build without network or special packages (text with every node kind, a table, code
blocks with each language case, every annotation kind with and without label and expanded, a Pharo snippet, an example snippet in each
combination of `noCode`, `codeExpanded`, `previewExpanded`, an element snippet with and without visible code, a slideshow made of a
`GtPdfwExamplesSlideshow` class in the examples package, a picture whose PNG file is written under `FileLocator temp / 'gtpdfw'`), nested
snippets five and six deep, pages linking to each other, to a page outside the export and to a missing page, and a table of contents.

---

## W15. Phases

### W15.1 Phase W1 — objects and the file writer
§W4, §W5.1–5.2, `GtPdfwRetainedState`, their views, the oracle with checks 1, 2 and 5, the W1 facts, the plain GT check.

### W15.2 Phase W2 — commands, targets, execution
§W5.3, §W5.6, §W6 except the text, image, form, outline, label, information and deferred-pages commands and their builder messages;
recording and records; problems (§W12, the classes and the writer's collection); oracle check 3; their views and facts.

### W15.3 Phase W3 — fonts and text
§W7, text commands and builder messages, oracle check 4, views and facts, the plain GT check.

### W15.4 Phase W4 — images, forms and navigation
§W5.4, §W5.5, §W5.7–5.10, their commands and builder messages, form records, views and facts.

### W15.5 Phase W5 — seeing how a PDF is written
§W10.1–10.6, the Preview views of §W13, the W5 examples. Starts with the debugger probe (milestone W5.1).

### W15.6 Phase W6 — layout and flow documents
§W8, §W9, their views and facts, the plain GT check.

### W15.7 Phase W7 — Lepiter export with raster figures
§W11 except §W11.8, §W12's Lepiter problems, the fixtures, the W7 views and facts.

### W15.8 Phase W8 — vector figures
§W11.8 and the W8 examples; raster figures stay the fallback.

### W15.9 Phase W9 — the Glamorous Toolkit Book and plain GT
1. Save the packages into the repository (§W0.3). In a **throw-away copy** of a plain GT image with gt4pdf loaded as §C6 says (item
   5's load), headless (§C6 scripts), export the Glamorous Toolkit
   Book: `GtPdfwLepiterExport database: (LeDatabasesRegistry defaultLogicalDatabase databaseNamed: 'Glamorous Toolkit Book')` with vector
   figures, a figure cache in `FileLocator temp / 'gtpdfw' / 'figures'`, `publicBaseUrl: 'https://book.gtoolkit.com/'`,
   `measuringMemory: true`, `figureLog:` a file in the work folder, to `FileLocator temp / 'gtpdfw' / 'gt-book.pdf'`; the script writes
   the result summary to `FileLocator temp / 'gtpdfw' / 'gt-book-summary.txt'`. When the image dies, the last logged line names the
   snippet (and example): add it to `skippedSnippets` (or the example to `skippedExamples`), log it in the decision log, and run again. Start with `skippedExamples:
   #('PatternScripterExamples>>moldableDataWrapperWrappedGitHubOrganizationDataScript')`. These settings are the class-side method
   `GtPdfwLepiterExport class>>gtBook` (answers the configured export, runs nothing); the script sends it `exportTo:`.
2. The oracle on the book file: checks 1 and 2 on the whole document (`GtPdfiNoBackend`); checks 3 and 4 on 10 recorded pages in the
   middle (`(n // 2 - 4) to: (n // 2 + 5)`, an export with `GtPdfwRecordPages`); check 5 on those pages only
   (`checkWithMutool:pages:`); in the same headless copy. If the mutool backend cannot read the book file in reasonable time, log it and
   run check 5 on the PDF of those pages alone.
3. Measurements, from the result (§W11.9): total time, time of the figures, PDF size, pages, figures by kind, problems by kind, the retained
   state at the end, and memory: after `Smalltalk garbageCollect`, `Smalltalk vm` old-space size and free old space before the export,
   after each chapter (the chapter source records them; report the largest, with its chapter) and after it; then the same export again with
   the filled cache. One milestone line in `PROGRESS.md` with the key numbers; the full list in the phase report.
4. Stepping: the player on the book chapter with the most PDF pages (from item 1's result), with the cache: time to the first step, the mean
   time per step over the first 100 steps, the time of one `stepBack` after 100 steps; and the inspection of the 10 recorded pages of item 2.
   In the development image, any long run is forked at priority 20 (below the MCP server's request processes) and yields between figures.
5. **Plain GT**: in a fresh plain Glamorous Toolkit image (the kickoff message names its folder), §C6: load, run every example of both parts
   with and without mutool, and repeat items 1 and 2 there. The phase is complete only when they pass there.

### W15.10 Phase W10 — documentation
§W17, after W9.

### W15.11 Phase report
§C0.8, for every phase; W9's report has the measurements of §W15.9 item 3 and 4.

---

## W16. Out of scope

Kerning, ligatures and complex-script shaping; right-to-left text; hyphenation and justification; fallback fonts (missing glyphs are
`.notdef` boxes with copyable text and a problem); fonts other than TrueType outlines (CFF, Type 1, Type 3, collections, variable fonts) and
the Standard 14 fonts; colour spaces other than DeviceRGB and DeviceGray; blend modes, transparency groups, gradients and shadings;
encryption, signatures, AcroForms, JavaScript; tagged PDF and PDF/A other than PDF/A-2b (§W5.11); object streams, xref streams, linearization, incremental updates;
editing or importing existing PDFs; downloads by the exporter (examples run as they are); vector capture of editor paragraphs, shadows,
gradients, filters and translucent layers (raster fallback).

---

## W17. Documentation (phase W10)

In the documentation database `gt4pdf` (folder `lepiter-gt4pdf/`), following §C5 entirely. W10 adds a section "Writing PDFs" to the
start page, which links these pages, changes the start page's sentence about the specification to say that it is in `spec/`
(`COMMON.md`, `INSTRUCTIONS.md`, `WRITER.md`), and its first sentence to say that gt4pdf also writes PDFs (GtPdfw); it changes nothing
else of the existing pages. Sizes are upper bounds in text snippets;
live content uses only fast examples that run no mutool (§C5.3):

| Page | At most | Live content |
|---|---|---|
| Writing PDFs with gt4pdf | 6 | the shapes script's Preview; a small flow document's Chapters |
| How a PDF is written | 9 | a script's Commands; its execution's Content bytes; the inspection's Commands; a write mode's Settings; the PDF/A-2b example's Objects written |
| Scripts and commands | 8 | a command record's Bytes; the state-tracker example's execution |
| Fonts and text | 8 | a face's Glyphs; a font resource's Codes; the glyph run of a face with a limited coverage |
| Flow documents | 8 | a laid-out page's Preview with boxes; `streamingFiveChapters`'s Retained state |
| Stepping through a PDF | 6 | the player on the shapes page (collapsed); the debugger in prose |
| Exporting Lepiter pages and databases | 10 | the fixture export with `GtPdfwNoFigures`: its result's Chapters and Problems; a raster figure example named by annotation, not previewed |
| The Glamorous Toolkit Book as a PDF | 6 | the book example and the full export's settings (`{{gtMethod:GtPdfwLepiterExport class>>gtBook}}`) by annotation, never run from the page |
| Design decisions of the writer | 11 | none (prose, no entry numbers) |

Numbers appear only as §C5 allows; no measurement of W9 appears as text. Log in `DECISIONS.md` every page added, merged or left out
compared with this table.
