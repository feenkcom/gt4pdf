# GtPdfi showcases

Sixteen pairs of small, realistic documents (`NN-name-a.pdf` → `NN-name-b.pdf`). Each pair differs in one way that people meet
in practice: a content edit someone asked for, or a technical change caused by a different tool or library version. Open a pair
in GT to see how GtPdfi explains the difference. These files are not tests: no example asserts anything about them.

The numbers below come from the reference scripts of the spec (`spec/reference/objectdiff.py`, `diffcheck.py`, `optypes.py`,
`pixeldiff.py`), on dumps made with mutool 1.25 at raster scale 1 (`analyse_showcases.py`, results in `analysis.json`). The
GtPdfi image computes the same facts. "Object differences" use the default noise rules (trailer `/ID`, Info dates, Producer and
Creator, and the content of metadata streams); the number in brackets is without them. "Cells" are the differing 16×16 pixel
cells of page 1 at raster scale 1.

| Pair | What changed | Object diffs | Page 1 operations | Main change categories | Cells |
|---|---|---|---|---|---|
| 01 signature-replaced | signature image swapped, placement scaled | 7 (9) | 80 → 80 | transform changed 1 | 27 |
| 02 typographic-apostrophe | `'` → `’` in a justified French text | 0 (2) | 228 → 228 | text changed 23, text moved 80 | 166 |
| 03 no-break-space | a no-break space typed as a normal space (German) | 0 (2) | 192 → 188 | text moved 8, text deleted 3, text changed 1, text position deleted 1 | 9 |
| 04 typo-fix | one misspelt word corrected | 0 (2) | 76 → 76 | text changed 1 | 4 |
| 05 statement-figures | a statement table updated to the next month | 0 (3) | 91 → 91 | text changed 17, text moved 3 | 60 |
| 06 paragraph-new-page | a paragraph inserted; the text flows onto page 2 | 3 (5) | 86 → 88 | text changed 15, text moved 3, … (page 2 only in B) | 357 |
| 07 list-item-removed | one checklist item removed, items renumbered | 0 (2) | 72 → 62 | text changed 3, 2 blocks deleted | 83 |
| 08 rebranding | new logo, heading colour and heading font | 6 (8) | 79 → 79 | colour changed 5, text style changed 5, transform changed 1 | 59 |
| 09 address-moved | address block moved to the window position, footer written first | 0 (2) | 89 → 89 | 2 moved blocks, text moved 1 | 27 |
| 10 resaved-compressed | the same page saved compressed, with object streams | 7 (7) | 39 → 39 | none | 0 |
| 11 kerning-tj | one `Tj` per line → `TJ` with kerning | 0 (1) | 17 → 17 | text deleted 4, text inserted 4 | 75 |
| 12 font-subset | simple TrueType font → Type0 subset with a tag prefix | 10 (11) | 23 → 23 | text changed 6 | 0 |
| 13 number-precision | coordinates written with 2 vs 4 decimals | 0 (1) | 53 → 53 | text moved 4, text style changed 2, geometry changed 1 | 14 |
| 14 metadata-only | only producer, dates, `/ID` and XMP differ | 1 (5) | 39 → 39 | none | 0 |
| 15 colour-space | black as DeviceRGB → DeviceGray and ICCBased | 2 (3) | 43 → 44 | colour inserted 6, colour deleted 5 | 0 |
| 16 other-writer | the same notice laid out by another writer (MuPDF Story) | 14 (15) | 30 → 29 | text style deleted 12, text inserted 7, … | 137 |

## Opening a pair in GT

```smalltalk
| folder backend document |
folder := GtPdfiFixtures specDirectory parent / 'showcases'.
backend := GtPdfiMutoolBackend rasterScale: 1.
document := [:name | GtPdfiDocument bytes: (folder / name) binaryContents name: name backend: backend].
GtPdfiDocumentDiff from: (document value: '02-typographic-apostrophe-a.pdf') to: (document value: '02-typographic-apostrophe-b.pdf')
```

The views named below are GtPdfi `<gtView>` methods, given by class and selector:
- **the document diff**: `GtPdfiDocumentDiff>>gtSummaryFor:`, `gtObjectsFor:`, `gtPagesFor:`, `gtNoiseRulesFor:`;
- **a page diff**: `GtPdfiPageDiff>>gtSideBySideFor:`, `gtChangeCategoriesFor:`, `gtOperationChangesFor:`, `gtBlockChangesFor:`,
  `gtOperationsSideBySideFor:`, `gtPixelCellsFor:`, and `GtPdfiMissingPageDiff>>gtRenderedFor:`;
- **a category**: `GtPdfiChangeCategory>>gtSideBySideFor:`, `gtChangedGlyphsSideBySideFor:`, `gtChangesFor:`;
- **a changed operation**: `GtPdfiChangedTextPositioningOperation>>gtMoveMapFor:` and `gtMovementFor:`,
  `GtPdfiChangedTextShowingOperation>>gtChangedGlyphsFor:` and `gtTextDifferenceFor:`,
  `GtPdfiChangedColorOperation>>gtColorDifferenceFor:`, `GtPdfiChangedFontOperation>>gtFontDifferenceFor:`,
  `GtPdfiChangedOperation>>gtOperandDifferencesFor:`;
- **pixels**: `GtPdfiPixelDiff>>gtCellsFor:` and `gtCellsSideBySideFor:`, `GtPdfiCellDiff>>gtSideBySideFor:` and `gtContextFor:`;
- **one document**: `GtPdfiDocument>>gtImagesFor:`, `gtFontsFor:`, `gtAnatomyFor:`, `GtPdfiFont>>gtWidthsFor:` and
  `gtGlyphsUsedFor:`.

---

## Content changes

### 01 — Signature replaced
**What changed.** A one-page letter (booking confirmation) is re-issued with another person's signature. The signature image
is replaced:
- A: 160 × 56 px, Indexed colour space with 16 ink shades in its own lookup stream;
- B: 210 × 64 px, 12 shades, another lookup stream.

The `cm` that places it keeps its origin and changes its scale (120 × 42 pt → 150 × 46 pt). Nothing else changes. The
signatures are synthetic pen strokes drawn by the generator.

**Why it is realistic.** Letter templates often put the signer's scanned signature in as an image. Swapping the signer swaps
only that image and its placement.

**What GtPdfi shows.**
- **Objects, 7 differences**, all on `…/XObject/Sig`: the image stream, `/Width`, `/Height`, `/Length`, the palette's
  `ColorSpace[2]` (hival 15 → 11), and the lookup stream `ColorSpace[3]` with its `/Length`.
- **Content diff**: 1 changed operation, the `cm` (category `transform changed`).
- **Pixels**: 27 cells, all in one band around the signature.

**Look at.**
- the document diff's `gtObjectsFor:`;
- the page diff's `gtSideBySideFor:` and `gtChangeCategoriesFor:`;
- the changed `cm` (`gtOperandDifferencesFor:`);
- `gtPixelCellsFor:`;
- `GtPdfiDocument>>gtImagesFor:` on A and on B.

### 02 — Typographic apostrophe
**What changed.** A French notice, justified. Its writer places **every word with its own `Tm`** and shows it with its own
`TJ`, in a Type0 font (Source Sans Pro subset, Identity-H, 2-byte codes). In A, the words with an elision use the straight
apostrophe (`l'association`, `qu'elle`, `aujourd'hui`). In B they use the typographic `’`.

The layout engine of B kerns `’` against its neighbours: the word's `TJ` carries two adjustments, e.g.
`[<…l> 14 <’> 32 <association>]`. So every such word gets narrower, the justification of its line changes, and every
following word on that line is re-placed, by 0.001 to 0.64 pt (e.g. `111.508 500 Tm` → `111.146 500 Tm`). Both fonts contain both
apostrophes, so nothing changes in the objects.

**Why it is realistic.** An editor's "smart quotes" replace `'` by `’` in a finished text. With word-by-word layout, a change
of one glyph's width moves the rest of the line.

**What GtPdfi shows.**
- **Objects**: 0 differences (2 without noise rules).
- **Content diff, one `BT` block, 228 → 228 operations**:
  - `text changed` 23: the words with an apostrophe, including the heading;
  - `text moved` 80: the `Tm` of the following words.
- **Pixels**: 166 cells, over the whole text.

**Look at.**
- `gtChangeCategoriesFor:`;
- the `text moved` category's `gtChangesFor:`, and on one moved `Tm` its `gtMoveMapFor:` and `gtMovementFor:` (tiny
  displacements);
- the `text changed` category's `gtChangedGlyphsSideBySideFor:`: the only glyph that differs is the apostrophe.

### 03 — No-break space
**What changed.** A German house notice about new bicycle racks, laid out like 02 (one `Tm` + `TJ` per word, justified). In
the correct version B, the reference "§ 12" keeps a NO-BREAK SPACE (U+00A0) between the section sign and the number, so it is
**one word**: one `Tm` and one `TJ` holding the no-break space glyph.

In the broken version A, the no-break space was replaced by an ordinary space. The layout splits the reference into two words,
an extra `Tm` + `TJ`, and leaves two artefacts behind "§": an empty `[] TJ` and an empty `<> '`. The two words are justified
like any others, so the gaps of that line change and the words after them move.

**Why it is realistic.** No-break spaces get lost when text is copied through a plain-text field or an editor that
"normalizes" whitespace.

**What GtPdfi shows.**
- **Objects**: 0 differences (2 without noise rules).
- **Content diff, 192 → 188 operations**:
  - `text changed` 1: "§" → "§ 12";
  - `text deleted` 3: the `TJ` of "12", the empty `TJ` and the `'`;
  - `text position deleted` 1: its `Tm`;
  - `text moved` 8: the rest of that line.
- **Pixels**: 9 cells, in one line.

**Look at.**
- `gtOperationChangesFor:`: the deleted operations sit next to the changed `TJ`;
- the changed `TJ`'s `gtTextDifferenceFor:` and `gtChangedGlyphsFor:`;
- `gtMoveMapFor:` on the moved words.

### 04 — Typo fixed
**What changed.** In the letter of 01, "caretkaer" is corrected to "caretaker". Same length, same line breaks.

**Why it is realistic.** This is the smallest correction a reader asks for.

**What GtPdfi shows.**
- **Objects**: 0 differences.
- **Content diff**: `text changed` 1, a single `Tj` in the third paragraph.
- **Pixels**: 4 cells, around the word.

**Look at.** The changed `Tj`'s `gtTextDifferenceFor:` and `gtChangedGlyphsFor:`, and `gtCellsSideBySideFor:`.

### 05 — Statement figures updated
**What changed.** A one-page monthly statement of a club account, re-issued for the next month. Every cell is placed by its
own `Tm`; amounts and balances are right-aligned, so their `x` depends on the width of the number.
- Dates and figures change (`Tj`).
- Amounts whose number of digits changes ("+ 480.00" → "+ 1,120.00") also move (`Tm`).
- Dates keep their width (Helvetica digits all have the same width) and only change their text.

**Why it is realistic.** A statement template is filled with new data every month.

**What GtPdfi shows.**
- **Objects**: 0 differences (3 without noise rules).
- **Content diff**: `text changed` 17, `text moved` 3.
- **Pixels**: 60 cells.

**Look at.** `gtChangeCategoriesFor:` (moved vs changed cells), `gtMoveMapFor:` on a re-aligned amount, and
`gtOperationsSideBySideFor:`.

### 06 — Paragraph inserted, text flows to a new page
**What changed.** A one-page guide (house rules of a community hall). B inserts a paragraph after the second one. The
paragraphs after it move down, the last paragraph no longer fits and goes to a **new page 2**, and the footer
"Page 1 of 1" becomes "Page 1 of 2".

**Why it is realistic.** This is the usual way a page count changes: a text is added in the middle of a document.

**What GtPdfi shows.**
- **Objects, 3 differences**: `Pages/Count` 1 → 2, `Pages/Kids[1]` added, and `/Size`.
- **Page 1, 86 → 88 operations**: the inserted paragraph, the paragraphs after it moved and re-paired. The block diff pairs
  blocks by their first operator, so it explains part of the shift as changed text (`text changed` 15, `text moved` 3,
  insertions and one deletion).
- **Page 2 exists only in B**: a `GtPdfiMissingPageDiff`.
- **Pixels**: 357 cells on page 1.

**Look at.**
- the document diff's `gtPagesFor:`;
- the missing page's `gtRenderedFor:`;
- page 1's `gtBlockChangesFor:`: how the shifted paragraphs are paired.

### 07 — List item removed and renumbered
**What changed.** A six-item checklist. Item 3 is removed and the items after it are renumbered and move up one line. Each
number and each item text is its own `BT` block at an absolute position.

**Why it is realistic.** Editing a numbered list renumbers everything after the edit.

**What GtPdfi shows.**
- **Objects**: 0 differences.
- **Content diff, 72 → 62 operations**: the numbers "3." to "5." stay where they were, so they match unchanged. The block diff
  sees the item *texts* as changed in place (`text changed` 3), and the last number and text as **2 deleted blocks**.
- **Pixels**: 83 cells.

This shows that a content diff explains *operations*, not intentions: a removal plus renumbering is equivalent to "the texts
shifted up and the last line disappeared".

**Look at.** `gtBlockChangesFor:` and `gtSideBySideFor:`.

### 08 — Rebranding
**What changed.** A one-page events programme gets a new identity:
- **Logo**: a generated image, a blue circle 64 × 64 px → a green banner 96 × 60 px, placed with a new `cm`.
- **Headings**: dark blue Helvetica-Bold → green Source Sans Pro Bold, a new embedded TrueType font, at a larger size.

The body text is unchanged.

**Why it is realistic.** A brand refresh changes the logo, the colours and the heading font, but not the text.

**What GtPdfi shows.**
- **Objects, 6 differences**: `Font/F3` added, the logo's stream, `/Width`, `/Height`, `/Length`, and `/Size`.
- **Content diff**: `colour changed` 5 and `text style changed` 5 (`rg` and `Tf` of the heading and the four dates),
  `transform changed` 1 (the logo's `cm`).
- **Pixels**: 59 cells.

**Look at.** `gtColorDifferenceFor:` on a changed `rg`, `gtFontDifferenceFor:` on a changed `Tf`, `GtPdfiDocument>>gtFontsFor:`
on B, and `gtImagesFor:`.

### 09 — Address block moved
**What changed.**
- The recipient's address moves from the left margin to the right, where a window envelope shows it (one `Td`).
- The new template also writes the footer (rule and address line) **before** the letter instead of after it.

**Why it is realistic.** Envelope formats change, and a template change reorders what is drawn without changing how it looks.

**What GtPdfi shows.**
- **Objects**: 0 differences.
- **Content diff**:
  - **2 moved blocks**: the footer rule `q…Q` (operations 76–82 → 0–6) and the footer text `BT…ET` (83–88 → 7–12);
  - `text moved` 1: the address block's `Td`.
- **Pixels**: 27 cells: the address in its old and new place. The moved footer looks the same.

**Look at.** `gtBlockChangesFor:` (the moved blocks), `gtMoveMapFor:` on the address `Td`, and `gtPixelCellsFor:`.

---

## Technical changes (no or almost no visual change)

### 10 — Re-saved: compressed, with object streams
**What changed.** The same notice, saved by a different tool:
- A has uncompressed content and a classic xref table.
- B has a Flate-compressed content stream, all dictionaries in an object stream, and an xref stream (PDF 1.5 style).

**What GtPdfi shows.**
- **Objects, 7 differences** (7 without noise rules too): an xref stream document's trailer *is* the xref stream dictionary,
  so `trailer/Type`, `/Filter`, `/DecodeParms`, `/W`, `/Index` and `/Length` are added, and `/Size` changes. The page
  content stream's own `/Filter` is not compared, because page `/Contents` are left to the content diff.
- **Content diff**: 0 changes. **Pixels**: 0 cells.

**Look at.** `gtObjectsFor:`, then `GtPdfiDocument>>gtAnatomyFor:` on A and on B (xref table vs object stream and xref stream).

### 11 — Kerning: `Tj` → `TJ`
**What changed.** A library upgrade turns on pair kerning: A shows each line with one `Tj`, B with a `TJ` array that tightens
pairs like `To`, `Wa`, `Yo`, `AV` (e.g. `[(T) 80 (omorrow: ) …] TJ`). The producer string changes too.

**What GtPdfi shows.**
- **Objects**: 0 differences (1 without noise rules: the Producer).
- **Content diff**: `text deleted` 4 and `text inserted` 4. A `Tj` and a `TJ` are different operators, so they are not paired
  as "changed".
- **Pixels**: 75 cells: the kerned letters shift by fractions of a point.

**Look at.** `gtOperationsSideBySideFor:` and `gtCellsSideBySideFor:`.

### 12 — Full font vs subset
**What changed.**
- **A**: the text in a simple TrueType font, `SourceSansPro-Regular` (the whole 233-glyph showcase font file, WinAnsi codes,
  `/Widths`).
- **B**: the same text in a Type0 font `KQWRTZ+SourceSansPro-Regular`, Identity-H. Its font file is a new subset with only
  the glyphs used, its codes are 2-byte glyph ids, and it has `/W` and a ToUnicode CMap.

The text looks identical, but every string's bytes are different.

**What GtPdfi shows.**
- **Objects, 10 differences**: on `Font/F1`, `Subtype`, `BaseFont` and `Encoding` change, `DescendantFonts` and `ToUnicode`
  are added, `FirstChar`, `LastChar`, `Widths` and `FontDescriptor` are removed; and `/Size` changes.
- **Content diff**: `text changed` 6, every `Tj`.
- **Pixels**: 0 cells.

**Look at.** The changed `Tj`'s `gtChangedGlyphsFor:` (same glyphs, different codes), `GtPdfiFont>>gtWidthsFor:` and
`gtGlyphsUsedFor:` on both fonts.

### 13 — Number precision: 2 vs 4 decimals
**What changed.** The same opening-hours page, written once with 2 and once with 4 decimals for computed values: the centred
title, right-aligned hours, the justified paragraph's word spacing and a frame.

**What GtPdfi shows.**
- **Objects**: 0 differences.
- **Content diff**: `text moved` 4, `text style changed` 2 (`Tw`), `geometry changed` 1 (`re`). The content diff compares
  numbers rounded to 3 decimals, so `112.48 540 Td` and `112.485 540 Td` differ: every displacement is 0.002–0.005 pt.
- **Pixels**: 14 cells, from anti-aliasing at sub-pixel offsets.

**Look at.** `gtOperandDifferencesFor:` on a changed `Td`, and `gtMovementFor:` (displacements of a few thousandths of a point).

### 14 — Only metadata differs
**What changed.** The same page exported twice, on different days, by different producers. Info `/Producer`,
`/CreationDate`, `/ModDate`, the second `/ID` element and the XMP packet differ.

**What GtPdfi shows.**
- **Objects**: 1 difference with the default noise rules, 5 without. The noise rules hide the trailer `/ID`, the Info dates
  and the Producer, and the *content* of the metadata stream, but not the metadata stream's `/Length`, so
  `trailer/Root/Metadata/Length` remains.
- **Content diff**: 0 changes. **Pixels**: 0 cells.

**Look at.** `gtNoiseRulesFor:` and `gtObjectsFor:`; switch a noise rule off to see what it hides.

### 15 — Colour space of black text
**What changed.** The same notice.
- A sets black as DeviceRGB (`0 0 0 rg`, `0 0 0 RG`).
- B uses DeviceGray (`0 g`, `0 G`) for the body and the rule, and an ICCBased colour space (`/CS0 cs 0 0 0 sc`, with a
  generated ICC profile) for the heading.

**What GtPdfi shows.**
- **Objects, 2 differences**: `Resources/ColorSpace` added, and `/Size`.
- **Content diff**: `colour deleted` 5, `colour inserted` 6. Different operators are never paired as "changed".
- **Pixels**: 0 cells.

**Look at.** `gtOperationChangesFor:`, and `GtPdfiColorOperation>>gtColorFor:` on both sides.

### 16 — Another writer
**What changed.** The same short notice, made by two different writers.
- **A**: this folder's hand-made writer, with simple TrueType fonts and justified lines set with `Td`/`Tw`/`Tj`.
- **B**: MuPDF's HTML Story layout and DocumentWriter (`story_writer.js`), with the same Source Sans Pro fonts embedded as
  Type0. B's content has a clip, a `cm`, and `Tm` + `TJ` with per-word positioning; B has no Info dictionary and has a
  `/Rotate` entry.

**What GtPdfi shows.**
- **Objects, 14 differences**: fonts restructured, `Info` removed, `Rotate` added.
- **Content diff, 30 → 29 operations**: almost every operation is deleted or inserted.
- **Pixels**: 137 cells: line breaks and glyph positions differ slightly.

This is the case where an object diff and an operation diff say "everything changed", and the side-by-side and the pixel
cells show what a reader would notice.

**Look at.** `gtSideBySideFor:` and `gtPixelCellsFor:`, then `GtPdfiDocument>>gtAnatomyFor:` and `gtFontsFor:` on both.

---

## Files and regeneration

- `make_showcases.py`: the generator, one function per pair. It uses `spec/corpus/corpuslib.py` for PDF values, the
  deterministic deflate encoder and font metrics. `python make_showcases.py [--mutool <mutool.exe>]` writes the 32 PDFs;
  `python make_showcases.py --check` regenerates them in memory and compares byte by byte. Pair 16 runs mutool
  (`story_writer.js`), whose output is deterministic too.
- Fonts: `make_showcases.py` subsets Source Sans Pro regular and 700 in memory (Latin-1 plus typographic punctuation), with
  `spec/corpus/subset_fonts.py`, from the unmodified fonts in `spec/corpus/fonts/` (SIL Open Font License 1.1,
  `spec/corpus/fonts/OFL-SourceSansPro.txt`). For pair 16 it writes the two subsets into the temporary folder that
  `story_writer.js` reads.
- `analyse_showcases.py <mutool.exe> <dumps folder>`: extracts the dumps at raster scale 1 and writes `analysis.json`, with
  the facts above per pair and per page.
- Everything in these documents is invented: the texts, the names, the addresses, the logos and the signature strokes.
