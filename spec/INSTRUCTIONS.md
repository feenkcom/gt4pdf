<!-- Generated from the Lepiter database "gt4pdf Spec" (lepiter-spec/). Edit the pages there and export them with the page "Export INSTRUCTIONS.md". -->

# GtPdfi — instructions for the implementing agent

You will build **GtPdfi**, a Glamorous Toolkit tool that inspects any PDF at the level of its file format and diffs two PDFs.
These instructions are the specification. They were written after a working prototype: every rule below was checked
against a generated corpus and 26 hand-made fixture PDFs. Follow them literally. Where they leave something open, they say so.

---

## 0. How to work

### 0.1 Scope and phases
The work has seven phases (§12). Phase 5 (operation types and typed changes, §14) was added after phases 1–4 had been implemented: it
starts from that implementation. Phase 6 (the documentation database, §15) starts from the phase-5 implementation and documents it;
it changes no model code. Phase 7 implements the two sections marked "phase 7", text from fonts (§7.8) and memory (§7.9), on top of
phase 6. **Each phase is done by one agent, which stops and reports at the end of its phase** (§12.5); the orchestrator then starts
the next one (§0.7). A phase agent may also start in the middle of a phase, continuing earlier work: then it reads `PROGRESS.md` and
`DECISIONS.md` (§0.5, §0.6) and the existing GtPdfi code first, and picks up at the first milestone not yet reached.

### 0.2 What is fixed and what you decide
Fixed (do not change, do not extend):
- the dump format: `gtpdfi-dump.schema.json` (§4);
- the public classes listed in §5, their names and responsibilities;
- the rules in §6 (byte scan), §7 (content and attribution), §8 (diff), the findings catalog in §9, the views in §10, the operation types,
  effect operations, typed changes, categories and their views in §14;
- the examples and facts in §11 and `fixtures/EXPECTED-FACTS.md`.

You decide:
- method names and internal structure, beyond the entry points named here;
- private helper classes, if they are prefixed `GtPdfi` and listed in your phase report — this includes null objects
  (`GtPdfiNo…`, `GtPdfiMissing…`) for absent values that §5 does not name;
- the JavaScript of the mutool extractor (§4.3), as long as its output conforms to the schema and passes the examples;
- the visual details of views (colours, layout), within §10.

Record the decisions you make in these areas, and your interpretations of unclear rules, in the decision log (§0.5).

### 0.3 When to stop and ask
Stop and ask the user, instead of choosing yourself, when:
- a rule here seems wrong, or contradicts another rule or a fact in `fixtures/EXPECTED-FACTS.md`, in the corpus facts
  (`corpus/corpus-facts.json`, `corpus/pair-facts.json`) or in the facts files of additional instructions (§0.4);
- the schema cannot express something you need;
- you would need a public class not in §5, a new external dependency, or a change outside the `GtPdfi-*` packages;
- the MCP tools to run examples (`exampleMethodRun`, `examplesInClassesRun`) are not available to you;
- a fact does not hold and you cannot find the cause in your own code within a reasonable effort.

Never "fix" a fact or the schema to make your code pass.

**Unattended runs.** When the kickoff message says the user is away, you cannot ask. Then, instead of stopping: record the question as
a `question` entry in `DECISIONS.md` with the option you take and why, mark it under "Blocked / waiting" in `PROGRESS.md`, and continue
with the option that stays closest to these instructions — never changing the design, the schema or a fact. If a question blocks
everything that remains, finish what you can and report. The user reviews those entries afterwards.

### 0.4 Files you are given (the `spec/` folder of the gt4pdf repository)
| File | What it is | Normative? |
|---|---|---|
| `INSTRUCTIONS.md` | this document | yes |
| `gtpdfi-dump.schema.json` | the dump format (JSON Schema 2020-12 subset) | yes |
| `text-encodings.json` | the texts of the codes of the three base encodings and of the glyph names of the standard Latin character set (§7.8) | yes |
| `fixtures/EXPECTED-FACTS.md` | expected facts for the fixtures and the corpus | yes |
| `fixtures/<name>/source.pdf`, `fixtures/<name>/dump/` | 26 fixture PDFs (f1–f22; f7, f8, f11 and f22 are pairs; f11 is used from phase 5 on; f12–f22 were added after phase 5, §11.2) and their mutool dumps (raster scale 0) | yes |
| `corpus/` | the corpus (§11.2): its PDFs, `corpus-facts.json` (per-document and per-page facts), `pair-facts.json` (facts of the diff pairs), `COVERAGE.md` (which rules each document exercises) and `make_corpus.py` (the generator). 22 PDFs, all in `corpus-facts.json`: `c01`–`c14` and the 4 diff pairs `p1`–`p4` | yes (PDFs and facts) |
| `check_validator_rejects.py` | the 13 rejection cases your reader must reject, each with the exact expected path | yes (cases and paths) |
| `validate_dump.py` | strict validator: the reference for every check and path rule of your reader | reference |
| `reference/dump-poc.js` | working proof-of-concept extractor for mutool 1.25.0 | no — you may start from it |
| `reference/run_extractor.py` | reference runner: directories, version probe, fallback, `run.json` | no |
| `reference/anatomy.py` (§6), `attribute.py` (§7.5), `text.py` (§7.8), `crosscheck.py` (§7.6), `diffcheck.py` (§8.4), `objectdiff.py` (§8.2), `pixeldiff.py` (§8.4.5), `optypes.py` (§14: types, effect operations, categories) | reference implementations that produced the facts | no — read them when a rule is unclear; the prose wins if they differ, and then tell the user |
| `make_fixtures.py`, `summarize_dump.py` | tooling that produced the fixtures | no |

Do not modify anything in `spec/`. Do not call the Python files from the image. The repository's `showcases/` folder holds
comparison pairs for people to look at. It is not part of this specification; phase 6 documents it (§15.5). The only files you
write outside the image are the two you maintain in the implementation folder — `implementation/` in the repository, next to `spec/`,
unless the message that hands you these instructions names another folder: the decision log `DECISIONS.md` (§0.5) and the progress
file `PROGRESS.md` (§0.6). In phase 6, the image's Lepiter store also writes the documentation database into the repository folder
`lepiter-gt4pdf/` (§15.2).

**Additional instructions.** The message that hands you these instructions may name an additional instructions file for the image
you work in. Read it right after this document. It may add rules of the image, a package that extends GtPdfi (§3), more facts and
more examples; it changes a rule of this document only where it says so explicitly. Without such a file, this document is complete.

### 0.5 Decision log
Maintain `DECISIONS.md` in the implementation folder (§0.4) while you implement. It records the important decisions of the
implementation so that the user can refine these instructions for later runs. It is read by people and by the next agent, so keep
entries short and factual.

**File rules**
- Create the file (and the `implementation` directory) if it does not exist. Write it with your file tools (Write/Edit), not through the image.
- Append only: never delete or rewrite earlier entries, also not those of earlier runs. If a decision replaces an earlier one, add a new
  entry that says `Supersedes D-007` and why.
- Each phase agent starts its work with a heading `# Run <date> — phase <N>`. Entry numbers (`D-001`, `D-002`, …) continue across
  phases, agents and runs.

**When**: write the entry when you make the decision, before or together with the code that depends on it — not only at the end of the
phase. Before the phase report, check that every decision of the phase is logged.

**What to log** (always):
1. **Interpretation** — a rule you found unclear, or that could reasonably be read another way, and how you read it.
2. **Choice** — a decision in an area §0.2 leaves to you that shapes more than one method: a private helper class, a data
   representation, an algorithm, a performance trade-off, how a view is organised.
3. **Question** — every §0.3 stop: your question, the user's answer, and what you did. (The log does not replace §0.3: a deviation
   from these instructions still needs the user's answer first.)
4. **Discovery** — something about the environment that these instructions do not say or get wrong: an image API that behaves
   differently, a mutool behaviour, a PDF case no rule covers, a fact that only held after unexpected work.
5. **Deviation** — anything the user allowed you to do differently from these instructions.

Do not log method names, routine refactorings, or decisions these instructions already make.

**Entry format** (Markdown, exactly these fields; omit a field only where marked optional):
```
## D-012 — Indirect /Length resolved before the stream object is parsed
- Phase: 1 · Date: 2026-11-03 · Kind: interpretation | choice | question | discovery | deviation
- Sections: §6.3; EXPECTED-FACTS, corpus facts
- Context: what made a decision necessary (1–3 sentences).
- Decision: what you did.
- Alternatives: what else was possible and why you did not take it. (optional for discoveries)
- Evidence: the example, fact or Class>>method that shows it. (optional)
- Suggested change to the instructions: concrete wording to add or change, or "none".
```

### 0.6 Progress file
Maintain `PROGRESS.md` in the implementation folder (§0.4): a brief status of the implementation that the user can read at any time.
Write it with your file tools, like the decision log. Update it **after every milestone below** (and when you stop to ask, §0.3).

**Format** (Markdown, keep the whole file short — a status, not a diary):
```
# GtPdfi progress

## Current status            ← replace this section on every update
- Updated: 2026-11-03 14:20 · Phase 1 · Last milestone: 1.3 Scan complete
- Examples: GtPdfiScanExamples 24/24 passed; GtPdfiDumpReaderExamples not started
- Next: 1.4 Dump reader
- Blocked / waiting for the user: none (or the open question, with its decision-log number)

## Milestones                ← append one line per milestone reached, never edit earlier lines
- 2026-11-03 11:05 · 1.1 Bytes, values, parser — 9 classes; GtPdfiScanExamples 12/12 (parser examples so far)
- 2026-11-03 14:20 · 1.3 Scan complete — f1–f10 + S1–S3 facts hold; decisions D-003…D-006
```

**Milestones** (in order; one line in the Milestones list each, with one sentence of result and the example counts):

| Phase | Milestones |
|---|---|
| 1 | 1.1 Bytes, values and object parser · 1.2 Sequential scan: segments and revisions · 1.3 Scan complete: xref tables and streams, stream decoding, object streams, checks, effective scanned table (`GtPdfiScanExamples` pass) · 1.4 Dump reader (`GtPdfiDumpReaderExamples` pass) · 1.5 Document structure from the fixture dumps (`GtPdfiDocumentExamples` pass) · 1.6 Mutool extractor and runner (`corpusPhase1` passes) · 1.7 Phase-1 views (`GtPdfiViewsExamples` pass) · 1.8 Phase report · 1.9 Views examples restructured to the selective rule of §11.3, and every view that calls another object's view method replaced by a `forward` view (§10) — both done at the start of phase 2 |
| 2 | 2.1 Tokenizer and operations · 2.2 Operator families, blocks, form invocations · 2.3 Codespace and graphics state · 2.4 Cross-check (`corpusPhase2` passes) · 2.5 Phase-2 views · 2.6 Phase report · 2.7 Rule conformance (done at the start of phase 3): every view that calls another object's view method replaced by a `forward` view (§10; milestone 1.9 did not do it), and operator effects expressed by polymorphism instead of the stored `effect` selector of D-016 (§7.2, §1); all examples still pass |
| 3 | 3.1 Expected and actual units, alignment · 3.2 Areas and point query · 3.3 Rendered views · 3.4 `corpusPhase3` passes · 3.5 Phase report |
| 4 | 4.1 Object diff · 4.2 Content diff · 4.3 Pixel diff · 4.4 Diff views · 4.5 `corpusPhase4` passes · 4.6 Phase report |
| 5 | 5.1 Operation types: every operation has the class of §14.2, all earlier examples still pass · 5.2 Effect operations and effect areas (§14.3) · 5.3 Operation-type views (§14.4) · 5.4 Typed changes and their views (§14.5) · 5.5 Change categories and the diff-view changes (§14.6) · 5.6 Phase-5 examples, view representatives and `corpusPhase5` pass (§14.7) · 5.7 Phase report |
| 6 | 6.1 Database created, named and registered (§15.2) · 6.2 Every page created with its title, and the start page with every link resolving · 6.3 What gt4pdf shows, Getting started and gt4pdf architecture · 6.4 The pages under the architecture, then Exploring with the views, Examples, fixtures and corpus, and Design decisions, with their live snippets · 6.5 `GtPdfiShowcaseExamples` and the showcase pages (§15.5) · 6.6 The checks of §15.7 pass · 6.7 Phase report |
| 7 | 7.1 Text maps of the fonts, and the font text of shown characters (§7.8, §14.4) · 7.2 Agreement with MuPDF over the fixtures and the corpus (`GtPdfiTextExamples` pass) · 7.3 Memory walk, parts, measurement and estimate (§7.9, `GtPdfiMemoryExamples` pass) · 7.4 Text-map and memory views (§10) and their view examples · 7.5 Phase report |

If a milestone cannot be reached as described (e.g. examples still fail), record it as reached only when it is; otherwise put the
reason under "Blocked / waiting" in the current status.

### 0.7 Agents
The Claude instance that the user hands these instructions to is the **orchestrator**. It implements nothing itself: it runs the
phases in order, each in one new subagent, the **phase agent**.
- **Before a phase**, the orchestrator reads `PROGRESS.md`. It skips a phase whose phase-report milestone is recorded, and starts the
  agent of the first phase that is not complete; that agent continues where the earlier work stopped (§0.1).
- **The prompt of a phase agent** says which phase to implement and gives: the paths of this document, of the `spec/` folder and of the
  implementation folder; the additional instructions file, if any (§0.4); that the user approved the design (§1, Approval) and whether
  the user is away (§0.3); and the phase reports of the earlier phases (§12.5), as their agents gave them. It tells the agent to read
  this document completely before it starts. It does not repeat, summarise or change the rules of this document.
- **A phase agent** implements its phase only. While it runs, it alone changes the image, `DECISIONS.md` and `PROGRESS.md`: the
  orchestrator never runs two phase agents at the same time. A phase agent may start subagents of its own for read-only work (exploring
  the image, reading the reference scripts, checking a fact against a dump); they compile nothing, run no examples and write no files.
- **After a phase report**, the orchestrator checks it against `PROGRESS.md` and continues with the next phase without asking, unless
  the report has an open question that needs the user's answer (§0.3), examples of this or an earlier phase fail, the report lists a
  deviation from this document, or the phase-report milestone is not recorded. Then it stops and reports to the user: the phase report
  and what it is waiting for. In an unattended run (§0.3) the recorded `question` entries do not stop it; it lists them at the end.
- **A correction** to a phase that has reported is made by a new agent for that phase, with the problem in its prompt. The orchestrator
  sends no further messages to a phase agent that has finished.
- **The final message** of the orchestrator, after phase 7 or when it stops: one line per phase (the milestones reached and the example
  counts), the open questions, and the decision-log entries that suggest a change to these instructions.

---

## 1. Rules for this work

These are the rules for GtPdfi. They are complete: apply no other coding conventions, unless additional instructions (§0.4) add
them explicitly.

**Coding conventions**:
- no `instVarNamed:`, no `respondsTo:`, no `isKindOf:`/`class =` checks to choose behaviour — use polymorphism;
- variants are classes, not symbols or strings — except values that are PDF data (an operator token, a name, a font name, a marker name);
- no `perform:` with a stored selector and no stored block to choose behaviour (Pluggable Selector / Pluggable Block): use
  polymorphism. The only allowed `perform:` is a conversion at a boundary: `GtPdfiDumpReader` mapping a JSON `kind` string to its
  check/convert method;
- absent concepts are null objects (§5 names, or your `GtPdfiNo…`/`GtPdfiMissing…` helpers), never `nil`;
- class-side factory methods with private `set…` initializers; eager initialization (no lazy initialization in accessors);
- temporaries in the innermost scope; `^cond ifTrue: [a] ifFalse: [b]` as one expression;
- **comments**: allowed only to state intent (why something is done, which PDF rule it implements, e.g. `"PDF 32000-1 §7.5.4: xref rows are 20 bytes"`).
  Never write comments that paraphrase what the code does. Keep them short and rare;
- classes subclass `Object`, or the GT or Pharo class their role needs (`Error` for an error, a Bloc element for an element); the
  class prefix is `GtPdfi`; an abstract class needs no special prefix, and a concrete class may have subclasses (`GtPdfiString` has);
- files through `FileReference` and `FileLocator`; JSON through `STONJSON` (§4.2); the `{}` brace array syntax is allowed;
- `printString`, `gtDisplayString` and `printOn:` may be used anywhere to display values (e.g. in view labels, descriptions and
  finding messages); never parse their output;
- the three packages of §3 use only classes and methods of plain GT and Pharo (and their own). Where an order of strings is a fact
  (§4.2, §14.6), compare by code point explicitly; do not rely on the default string comparison, which an image may change.

**Tools**: use the image's MCP tools directly (no HTTP); batch reads and compiles; never compile code through `smalltalkCodeEvaluation`.
Create classes with the image's class-creation tool, in the package of §3, with all their instance variables when you can: the first
instance-variable change of an existing class can be slow. `smalltalkCodeEvaluation` may be used for read-only
diagnostics (inspecting objects your code built, trying a snippet) — never to compile, and never to create or delete files outside
`FileLocator temp / 'gtpdfi'` — except in phase 6, where evaluations create, register and fill the documentation database through the
Lepiter API (§15.1 rule 6). The only files you write outside the image and that temporary directory are the decision log (§0.5) and
the progress file (§0.6); the Lepiter store writes the database files.

**Agents**:
- Start subagents only as §0.7 says. Everything a phase agent needs is in this document, the spec files, the image and the reports
  of the earlier phases.
- When §0.3 says stop and ask, stop and ask, also where other guidance tells you to keep trying without asking. The decision log
  (§0.5), the progress file (§0.6) and the phase reports (§12.5) are the only records the agents write, and in phase 6 the
  documentation database (§15).

**Approval**: the user approves this design in the message that hands you these instructions; that approval covers compiling
code that implements it, running the GtPdfi examples and, in phase 6, creating, registering and filling the documentation database. The orchestrator passes this approval on to every phase agent (§0.7). If
the user's message does not give it, ask before compiling. §0.3 lists when you must stop anyway.

**Examples instead of tests**: GtPdfi is verified with **GT examples** (`<gtExample>` methods), not SUnit tests (§11).
Run them **whenever you want, as often as you want** — while developing, not only at the end — with the MCP tools
`exampleMethodRun` (one example) and `examplesInClassesRun` (all examples of the given classes).

**Intended exceptions** to the conventions above:
- inside `GtPdfiDumpReader` (and only there), the parsed JSON values are foreign objects (`Dictionary`, `Array`, `String`, `SmallInteger`,
  `Float`, `Boolean`, `nil` from `STONJSON`); the reader may check them with Pharo's existing testing messages (`isDictionary`,
  `isArray`, `isString`, `isInteger`, `isFloat`, `isNumber`, `isBoolean`, `isNil`) — conversion at the boundary. Do not add extension
  methods to these classes;
- `GtPdfiUnitKind` is a value object compared by equality (it is the alignment key of §7.5);
- `GtPdfiFixtures class>>specDirectory` answers the default when nothing was set (class-side configuration, §11.2);
- the memory walk (§7.9) is reflection by nature: `GtPdfiMemoryWalk` reads slots with `instVarAt:` and `basicAt:`, measures with
  `sizeInMemory`, leaves out classes and symbols with `isBehavior` and `isSymbol`, and decides which objects to enter by the name of
  their class's package and a fixed list of Pharo collection classes;
- the colour swatch (§14.4) checks the colour components of a `GtPdfiGraphicsState` with `isNumber`: they are numbers or, for pattern
  names, strings (D-019), and an invalid colour (wrong count, non-numbers) shows no swatch (D-045).

---

## 2. What the tool is for (short background)

A PDF has four layers: (1) **file syntax** — header, numbered objects, cross-reference (xref) tables or streams, trailers,
`startxref`, `%%EOF`; incremental updates append new revisions; (2) **document structure** — catalog, page tree, pages with
resources, annotations; (3) **content streams** — a postfix operator language (`q`, `cm`, `re`, `f`, `BT`, `Tf`, `Tj`, `Do`…)
executed in order; (4) **fonts** — the bytes shown by `Tj` are codes; the font's encoding or CMap splits them into glyphs.

The user must be able to see, for any PDF: the bytes and how they divide into sections; every object; every operator with its
byte range; and **which operator produced which mark on the rendered page** (and back: click a mark, get the operator).
For two PDFs: what changed, at object level and at operator level, and where on the page.

Verified facts this design rests on:
- MuPDF (`mutool`, located as in §4.4; its folder says 1.24.2, the binary reports **1.25.0**; all facts are for 1.25.0) reports, per
  page, the drawing events in emission order with geometry. Matching them to our own tokenized operators by the rules in §7
  attributes every rendered unit except those of appearances MuPDF synthesizes itself (no operators exist for them).
- MuPDF's JavaScript can only *extract*; it runs out of memory on real work. All interpretation is done in Smalltalk.
- GtPdfi has its own object parser and content-stream interpreter; it uses no PDF library of the image.

---

## 3. Architecture

```
PDF bytes ──► GtPdfiScanner (Smalltalk) ─────────────► "as written" layer   (GtPdfiScan: revisions, segments, xref, objects with byte ranges)
     │
     └──► backend (GtPdfiMutoolBackend) ─► dump files ─► GtPdfiDumpReader (strict) ─► "as the backend sees it" layer
                                                                                       (GtPdfiDump: objects, pages, events, rasters)
GtPdfiDocument joins both layers (§5.5) and derives:
  document structure (pages, resources, fonts, XObjects, annotations)   ← from the effective object table
  content (tokenized operations, blocks, graphics state)                ← Smalltalk, from decoded stream bytes
  rendering + attribution (events ↔ operations)                          ← §7
  findings                                                               ← §9
GtPdfiDocumentDiff compares two GtPdfiDocuments                          ← §8
```

Packages: `GtPdfi-Model` (everything except the mutool code and the examples, including all `<gtView>` methods),
`GtPdfi-Mutool` (backend, runner, extractor script, mutool locations), `GtPdfi-Examples` (examples, the fixture access class and the
corpus classes). Additional instructions (§0.4) may add a package that depends on these three; the three packages never refer to it.

Entry points (exact selectors):

```pharo
GtPdfiDocument bytes: aByteArray name: aString backend: aBackend
GtPdfiDocument file: aFileReference backend: aBackend
GtPdfiMutoolBackend default                 "mutool from GtPdfiMutoolLocation executable (§4.4), raster scale 2"
GtPdfiMutoolBackend rasterScale: aNumber    "0 = no rasters"
GtPdfiMutoolBackend executable: aFileReference rasterScale: aNumber   "an explicit mutool executable"
GtPdfiNoBackend new                         "scan only"
GtPdfiDumpBackend source: aDumpSource       "an already produced dump (examples use it with the fixture dumps)"
GtPdfiDocumentDiff from: aDocument to: anotherDocument
GtPdfiDocumentDiff from: aDocument to: anotherDocument noiseRules: aCollection   "default: GtPdfiNoiseRule defaultRules"
```

---

## 4. The dump contract

### 4.1 Format
A dump is a set of files (a directory, or in memory):
`manifest.json`, `objects.json`, `pages/NNNN.json` (4 digits, 1-based), `pages/NNNN.png` (optional), `streams/<num>.raw`,
`streams/<num>.decoded`, and `run.json` (written by the runner; optional).
The JSON files must validate against `gtpdfi-dump.schema.json` (`manifest` = root, `objects.json` = `#/$defs/objectsFile`,
pages = `#/$defs/pageFile`, `run.json` = `#/$defs/runFile`). `validate_dump.py` shows the extra cross-file checks.

Semantics the schema cannot express:
- **Device space**: all geometry is in MuPDF device space at scale 1 (unit = 1 point, origin top-left of the page bounds,
  y downwards). `userToDevice` converts PDF user space to device space. Raster pixel = device coordinate × `raster.scale`.
- `bbox` of a path event = bounds of its transformed points (control points included), not widened by the line width.
- Glyphs: `trm` is the glyph matrix (glyph space → device space; glyph space unit = 1 em); `origin` = (`trm[4]`, `trm[5]`);
  `size` = √(trm[2]² + trm[3]²); `advance` = the glyph's horizontal advance in em (e.g. Helvetica `H` = 0.722).
- Values: references carry only the object number (MuPDF does not expose generations). Strings are bytes as lowercase hex.
  Dictionary entries keep the backend's order; never rely on that order.
- `objects.json` lists every object number from 1 to `count − 1`; a free or missing object is `{"kind": "missing"}`.
  `manifest.objects.count` includes object 0.
- `sources` of a page: first `pageContents`, then every annotation (`getAnnotations` order), then every widget (`getWidgets` order).
  Events are in emission order, one list per source. `annotsIndex` is the 0-based position of the source's annotation or widget
  in the page's `/Annots` array (`null` for `pageContents`); it identifies the annotation. `objectNum` is the annotation's object
  number, or 0 when the `/Annots` entry is a dictionary written directly in the array (f17).
- `operatorNames` (only for `pageContents`; annotations and widgets have `[]`) is the sequence MuPDF's processor reports for the
  page content streams. It never contains `gs`, `BI` (inline images), `"` (the extractor cannot install `op_dquote`, §4.3) or `Do` of
  form XObjects, never contains unknown operators, and uses `SCN`/`scn` for both `SC`/`SCN` and `sc`/`scn` (MuPDF cannot distinguish
  them). MuPDF reports a `d` for a `gs` whose ExtGState has `/D` (it applies the dash through its `d` callback). It is only used for
  the cross-check (§7.6).
- `appearanceObjectNum`: the appearance stream the backend used: `/AP /N` if it is a stream; if `/AP /N` is a dictionary,
  the stream selected by `/AS`; otherwise `null` (MuPDF then synthesizes an appearance, or renders nothing).
- `manifest.source.fileName` is informational (the runner names the file `input.pdf`); the document name comes from the caller.
- `run.json`: `stderr` keeps every line the backend printed; `failedPages` lists pages whose extraction crashed. A page listed in
  `failedPages` has no `pages/NNNN.json`; that is the only case where a page file named in the manifest may be missing.
  The reference runner records `executable` by its file name only and runs mutool in `spec/`, so that the arguments name the
  files inside `spec/` relative to it (with `/`): the committed dumps carry no paths of the machine that made them.

### 4.2 The strict reader (`GtPdfiDumpReader`)
- Reads a `GtPdfiDumpSource`: `GtPdfiDirectoryDumpSource` on a `FileReference`, or `GtPdfiInMemoryDumpSource` on a dictionary
  file name → bytes (used by the rejection examples, which load the f2 dump into memory and mutate it).
- Read file bytes, decode them as UTF-8 (`utf8Decoded`), parse with `STONJSON fromString:`; write `run.json` with `STONJSON toString:`.
  Known `STONJSON` limits you do not need to work around: a duplicate key keeps its last value, trailing text after the JSON is ignored,
  and STON syntax beyond JSON is also accepted.
- The reader is **hand-coded**, one check method per schema definition; it does not read `gtpdfi-dump.schema.json` at run time (the
  model must not depend on `spec/`). It enforces **every** constraint of the schema (types, required and unexpected keys, `const`,
  `enum`, `pattern`, `minimum`/`maximum`/`exclusiveMinimum`, `minLength`, `minItems`/`maxItems`) and the cross-file checks of
  `validate_dump.py`: object entries numbered exactly 1, 2, 3, … without gaps; `objects.count` = entries + 1; every
  `rawFile`/`decodedFile` exists and `rawLength` = raw file size; manifest pages numbered `1..pageCount` in order and exactly
  `pageCount` entries; every page file exists unless the page is in `run.json` `failedPages`; a page file's `number` equals the
  manifest's; a raster file exists.
- Errors are `GtPdfiDumpFormatError`s answering `path` and `messageText`. **Path rule**: the file name, then `.key` for an object
  member and `[i]` for an array item (e.g. `pages/0001.json.sources[0].events[3]`). A missing or unexpected key is reported at
  `<container>.<key>`. A tagged union (value, object entry, event — the schema `oneOf`s whose alternatives all have a constant
  `kind`) is dispatched on its `kind`: a missing or unknown `kind` is reported at `<union>.kind`; otherwise errors inside are reported
  at their own path. Other `oneOf`s (nullable values) report at the value's path. A missing or unparseable JSON file is reported at the
  bare file name (e.g. `objects.json`). Within one JSON object, check missing required keys
  (in schema order), then unexpected keys (in sorted order **by code point**, compared explicitly code point by code point), then
  the members (in schema order). The reader stops at the first error,
  checking in this order (as `validate_dump.py` does): `manifest.json`; `run.json` if present (its `failedPages` is needed below);
  `objects.json`; the stream files of each object entry in order; object numbering; `objects.count`; the manifest page list; then for
  each page in order its file's existence, its content, its `number` and its raster file. `check_validator_rejects.py` lists 13 cases
  (applied to the f2 dump) with the exact expected path of each.
- A rejected dump never produces a backend layer. With `GtPdfiDumpBackend` the error is signalled. With `GtPdfiMutoolBackend`
  the document is built from the scan only and gets a `GtPdfiBackendFailedFinding` carrying the error message.

### 4.3 The mutool extractor (you write it)
`GtPdfiMutoolBackend` stores the extractor JavaScript in methods and writes it, with LF line endings (`withUnixLineEndings`), to a
temporary file before each run. It must produce exactly the schema. Keep the script in several short class-side methods (e.g. one per
JavaScript function, each answering a string literal of a few hundred characters) and answer their concatenation from one method, so
that every part can be read and fixed on its own. `reference/dump-poc.js` is a working
version for mutool 1.25.0 and 1.28.6 (item 15 below); you may start from it, but you own the result. Invocation contract:
`mutool run <script> <pdf> <outDir> <rasterScale> <what> <backendVersion>` where `what` is `all`, `document` (manifest and objects
only) or `page:<n>`.

Verified mutool 1.25.0 behaviours you must respect (each one cost time in the prototype):
1. Installing an `op_Do_form` or an `op_BI` processor callback **crashes** mutool (`op_Do_form` on a page whose contents invoke a form
   XObject, `op_BI` on fixture f10). Never install either. Installing `op_dquote` makes `PDFPage.process` throw "TypeError: number is
   not callable" on every page with a `"` (corpus `c13-double-quote.pdf`); do not install it either, so `operatorNames` never contains
   `"` (MuPDF then reports nothing for it, not even its word and character spacing).
2. MuPDF does not call `op_gs_*` reliably; do not report `gs`. For an ExtGState with `/D` it calls `op_d` (reported as `d` at the
   position of the `gs`); `/LW`, `/LC`, `/LJ`, `/ML`, `/RI`, `/FL` and `/Font` report nothing (corpus `c01`, `c14-extgstate.pdf`).
3. `op_Tj` and friends receive a reused, untruncated buffer as the string; never use processor string arguments.
4. `PDFObject.get(key)` and `resolve()` answer a JavaScript `null` (not a PDF null) when absent — guard before calling methods.
5. `isStream()` is true on the indirect reference and false on its `resolve()`d value; read streams from the indirect object.
6. `annotation.process()` only reports the wrapper `q cm Q`; do not use it (annotation `operatorNames` is `[]`).
7. Widgets are not included in `runPageAnnots`; use `page.getWidgets()` and `widget.run(device, matrix)`.
8. `strokeText(text, stroke, ctm, …)` and `clipStrokeText(text, stroke, ctm)` take the stroke state second.
9. `Path.rect(x0, y0, x1, y1)` takes corners, not width and height.
10. mujs (MuPDF's JavaScript) has no `Proxy`, no `String.prototype.substr`; `fn.apply` with a few hundred arguments overflows its stack;
    building strings with `s += c` exhausts memory. Write output through `Buffer` (`write`, `save`), not one big JS string.
11. mujs cannot create directories: the runner creates `<outDir>`, `<outDir>/streams` and `<outDir>/pages` first.
12. There is no version API in JS: the runner runs the mutool executable **with no arguments at all** and takes the version from the
    line `mutool version X.Y.Z` (look in stdout and stderr), then passes it as the last argument.
13. `readFile(path).length` is the file size; `doc.getVersion()` answers `{major, minor}`; colour spaces print as their name;
    `font.advanceGlyph(gid, 0)` answers the advance in em. Never ask it for a glyph with gid −1 (§7.5): write advance 0 for such a
    glyph. Asking prints `FT_Get_Advance(…,-1): invalid glyph index` on stderr and answers a meaningless value. `strokePath` receives
    `undefined` as the colour space of the Lab colour of corpus `c01`: guard before calling `getName` on a colour space
    (`colorSpaceName` then writes `String(cs)`).
14. Neither `getAnnotations()` nor `getWidgets()` answers the position in `/Annots`. Find it (`annotsIndex`, §4.1) in the page's
    `/Annots` array: an indirect entry matches when its `asIndirect()` equals the annotation object's, a direct entry when
    `entry.compare(object)` is false (`compare` answers 0 for equal objects; it is not an equality test). A direct annotation has no
    object number (`isIndirect()` is false): write `objectNum` 0. f17.
15. **Later versions** (checked with 1.28.6, the mutool of Glamorous Toolkit on macOS). Three calls answer differently from 1.26 on;
    the extractor reads each through whichever form exists:
    - the stroke state of `strokePath`, `clipStrokePath`, `strokeText` and `clipStrokeText` is a `StrokeState`: its width is
      `getLineWidth()`, and `stroke.lineWidth` is undefined (the key would be missing, and the dump rejected);
    - `doc.getVersion()` answers one number (`14` for PDF 1.4) instead of `{major, minor}`;
    - a colour space prints as `[ColorSpace DeviceRGB]`; its name is `getName()`, which 1.25 does not have.
    Two behaviours change as well, which the facts (made with 1.25.0) do not cover: from 1.26 an unescaped CR LF in a literal string
    is one LF, as PDF 32000-1 reads it, so the glyphs of such a string no longer match §6 rule 3 (f16); from 1.28 the glyphs of
    clip-mode text (`7 Tr`) come in one `clipText` at `ET`, in another order (f15). The corpus facts and the text agreement over the
    corpus hold on 1.28.6.

### 4.4 The runner (`GtPdfiMutoolRunner`)
- Executable: `GtPdfiMutoolLocation executable` answers a `FileReference`, or outside Windows a command on the `PATH` (lookup below). `GtPdfiMutoolBackend>>isAvailable` is
  `executable exists`. Never test the existence through a string: `asString` of a `FileReference` is `'File @ …'` and of a
  `FileLocator` `'{imageDirectory}\…'`, so such a test is always false and every mutool example would pass vacuously through its
  availability guard. If the executable does not exist, there is no backend layer: the document is built from the scan only with a
  `GtPdfiBackendFailedFinding`.
- **Mutool locations** (package `GtPdfi-Mutool`). `GtPdfiMutoolLocation` is abstract; each concrete subclass is one place where mutool
  may be installed and answers `executable` (a `FileReference`) and `priority` (lower is tried first). The class side
  `GtPdfiMutoolLocation executable` instantiates every subclass, sorts them by `priority`, and answers the executable of the first whose
  `executable exists`; when none exists, the executable of the first one, so that the "not available" finding names where mutool was
  expected. Keep the hierarchy one level deep (only concrete leaves under the abstract root), so that `subclasses` is exactly the list of
  locations; no `perform:`, no class-name checks. The main package has two locations:
  - `GtPdfiImageDirectoryMutoolLocation`, priority 1: `FileLocator imageDirectory asFileReference / 'libraries-extra' /
    'mutool-1.24.2' / 'mutool.exe'`, where a GT install on Windows has it;
  - `GtPdfiPathMutoolLocation`, priority 2: outside Windows, mutool is assumed to be on the `PATH` (the user adds it there), so this
    location is present when `OSPlatform current isWindows` is false, and only then (it overrides the testing method of the root).
    Its executable is a `GtPdfiExecutableOnPath` named `mutool`: a small private class that answers the part of the `FileReference`
    protocol that GtPdfi uses on an executable: `exists` (always true), `fullName` (the name, which the process API looks up on the
    `PATH`) and `printOn:` (the name).

  Additional instructions may add a location in their own package. `GtPdfiMutoolBackend executable:rasterScale:` bypasses the lookup.
- Run commands with GT's process API: `GtExternalProcessBuilder new command: executable fullName; args: anArrayOfStrings; pipeStdout;
  pipeStderr; output` answers a `GtNativeExternalProcessOutput` with `stdout` and `stderr` (strings, empty when nothing was printed)
  and `status`. The exit status is `status code` when `status hasCode`; a process that did not start (e.g. a missing executable) has
  `status hasCode` false — record exit status −1 for it. There is no timeout; accept that.
- The version probe (executable with no arguments, §4.3.12) runs once when the backend is created; it is not recorded in `run.json`.
- Work in a fresh directory `FileLocator temp / 'gtpdfi' / UUID new asString`. Write the PDF bytes as `input.pdf` and the script there.
- `stderr` lines: split the `stderr` string at CRLF, LF or CR and drop empty lines. If no `mutool version` line is found, the version is `unknown`.
  Reading an object number that is in no xref section makes MuPDF print `format error: cannot find object in xref (N 0 R)` and
  `warning: cannot load object (N 0 R) into cache`. The extractor reads every number from 1 to `count − 1`, so these lines come from
  the extractor, not from the file: `run.json` keeps them, but such a line that names a number the dump lists as `missing` raises no
  finding (f18).
- Run `all`. If the exit status is not 0: run `document`; if that succeeds, run `page:<n>` for every page, record every page whose run
  fails in `failedPages` and delete its partial files. Write `run.json` with every invocation (arguments, exit status, stderr lines).
- If `document` fails too, or the strict reader rejects the result, there is no backend layer: the document is built from the scan only,
  with a `GtPdfiBackendFailedFinding`.
- Read the directory with the strict reader into memory, then delete the directory.

---

## 5. Domain model (public classes)

"Range" = `GtPdfiByteRange` (source + start + stop, 0-based, stop exclusive). Null objects are listed with their family.

### 5.1 Bytes
- `GtPdfiByteSource` (abstract): `GtPdfiFile` (the PDF bytes and name), `GtPdfiDecodedStream` (decoded bytes of one stream object).
- `GtPdfiByteRange`; null object `GtPdfiNoRange`.

### 5.2 As-written layer (§6)
- `GtPdfiScanner` → `GtPdfiScan` (header version — a `GtPdfiVersion` with major and minor — or `GtPdfiNoVersion`, revisions,
  segments in file order, scanned object table, findings).
- `GtPdfiRevision` (index, range, its objects, its xref sections — usually one, two with a `/XRefStm` hybrid —, its trailer, its
  `startxref`, its `%%EOF`; the last three may be `GtPdfiNoTrailer`, `GtPdfiNoStartxref`, `GtPdfiNoEof`). `GtPdfiTrailer` wraps a
  trailer dictionary and its range: the dictionary of a trailer segment, or — in a revision without a trailer segment that has an xref
  stream (f6, f9) — the xref stream's dictionary with the range of that object segment. Only a revision with neither has `GtPdfiNoTrailer`.
  The first revision of a linearized file (§6 rule 8) has two trailers: its trailer is the first-page trailer, which holds the document
  trailer's entries (the main trailer has only `/Size`, ISO 32000-1 Annex F), and its `%%EOF` is the last one of the revision (f13).
  `GtPdfiScan>>isLinearized` answers whether the file is linearized.
- Segments (abstract `GtPdfiSegment`, each with a range): `GtPdfiHeaderSegment`, `GtPdfiObjectSegment`, `GtPdfiXrefTableSegment`,
  `GtPdfiTrailerSegment`, `GtPdfiStartxrefSegment`, `GtPdfiEofSegment`, `GtPdfiWhitespaceSegment`, `GtPdfiUnrecognizedSegment`.
- `GtPdfiXrefSection` (abstract): `GtPdfiXrefTable`, `GtPdfiXrefStream`. Entries (abstract `GtPdfiXrefEntry`): `GtPdfiInUseXrefEntry`
  (declared offset), `GtPdfiFreeXrefEntry`, `GtPdfiCompressedXrefEntry` (object stream number, index).
  Each entry answers what it points at: an in-use entry the object segment at its offset, a compressed entry the object found in
  that object stream at that index (an indirect object, not a segment), or `GtPdfiNoTarget`.
- `GtPdfiObjectParser`: parses COS syntax into values with ranges.

### 5.3 Values and objects (shared by both layers)
- `GtPdfiValue` (abstract): `GtPdfiNull`, `GtPdfiBoolean`, `GtPdfiInteger`, `GtPdfiReal`, `GtPdfiName`, `GtPdfiString`
  (subclasses `GtPdfiLiteralString`, `GtPdfiHexString` — the scan knows the form; backend values are plain `GtPdfiString`),
  `GtPdfiArray`, `GtPdfiDictionary` (ordered key/value pairs; lookup by key), `GtPdfiReference` (number, generation; backend
  references have generation 0).
- `GtPdfiIndirectObject` (number, generation, value, range, owning revision or `GtPdfiNoRevision`, location).
  Locations: `GtPdfiFileLocation` (offset in the file) and `GtPdfiObjectStreamLocation` (object stream number, index); `GtPdfiNoLocation` for backend-only objects.
- `GtPdfiStream`: the value of a stream object (a `GtPdfiValue` subclass holding its dictionary, its raw bytes, and its decoded bytes as
  `GtPdfiDecodedStream` or `GtPdfiUndecodedStream` with the reason). A stream is always the value of a `GtPdfiIndirectObject`.
- `GtPdfiObjectTable` (number → object; `resolve:` answers the object or `GtPdfiMissingObject`; `referrersOf:`).
- **How references resolve** (no re-binding after construction): every value knows its **owner** — the indirect object it is part of,
  or the trailer it is part of — and every owner knows its table. Owners from the scan (scanned objects of every revision, scan
  trailers) use the scan's effective scanned table (§6.10); the scanner builds that table at the end of the scan and gives it to them.
  Owners of the document (the objects of the effective table, §5.5, which are new `GtPdfiIndirectObject`s, and the dump trailer) use
  the document's effective table. A reference resolves in its owner's table; views open the referenced object and list referrers
  through it. Queries across the document (e.g. the pages using a font) are answered by `GtPdfiDocument`.

### 5.4 Backend layer (phase 1, including everything the dump contains)
- `GtPdfiBackend` (abstract): `GtPdfiMutoolBackend`, `GtPdfiDumpBackend`, `GtPdfiNoBackend`.
- `GtPdfiDumpSource` (abstract): `GtPdfiDirectoryDumpSource`, `GtPdfiInMemoryDumpSource`. `GtPdfiDumpReader`, `GtPdfiDumpFormatError`.
- `GtPdfiDump` (manifest facts, backend object table, page dumps, run record); `GtPdfiRunRecord` / `GtPdfiNoRunRecord`.
- `GtPdfiPageDump` (number, objectNum, bounds, userToDevice, raster, source dumps) and `GtPdfiFailedPageDump` (a page in `failedPages`);
  `GtPdfiSourceDump` (kind as data, objectNum, annotsIndex or none, annotationType, appearanceObjectNum or none, operatorNames, events).
- Events (one class per schema event kind, holding exactly the schema fields; the schema's `marker` kind is split into
  `GtPdfiPopClipEvent` and `GtPdfiStructureMarkerEvent`, so 11 classes for 10 kinds): `GtPdfiFillPathEvent`, `GtPdfiStrokePathEvent`,
  `GtPdfiClipPathEvent`, `GtPdfiClipStrokePathEvent`, `GtPdfiTextEvent`, `GtPdfiImageEvent`, `GtPdfiImageMaskEvent`,
  `GtPdfiClipImageMaskEvent`, `GtPdfiShadingEvent`, `GtPdfiPopClipEvent`, `GtPdfiStructureMarkerEvent` (all other markers; marker
  name kept as data). Text modes as classes: `GtPdfiFillTextMode`, `GtPdfiStrokeTextMode`, `GtPdfiClipTextMode`,
  `GtPdfiClipStrokeTextMode`, `GtPdfiInvisibleTextMode`. `GtPdfiGlyph` and its subclass `GtPdfiCharacterContinuation` (a glyph with gid −1, §7.5), `GtPdfiPath` (segments).
- `GtPdfiRaster` (PNG bytes, scale, size; answers a `Form` via `PNGReadWriter formFromStream:` each time it is asked) / `GtPdfiNoRaster`.
  The phase-1 Raster view of a page uses the raster of its page dump.

### 5.5 Document structure
- `GtPdfiDocument` (file, scan, dump or `GtPdfiNoDump`, effective object table, pages, findings).
- **Effective object table**: with a backend layer, one entry per backend object (entries of kind `missing` are not objects), whose
  value is the backend value and whose range, revision and location come from the scanned object with the same number in the
  effective scanned table (§6.10) — or null objects when the scan has no such object. An object present in only one of the two
  tables gives `GtPdfiObjectMismatchFinding`. Without a backend layer, the effective table is the effective scanned table.
  Stream decoded bytes come from the backend when it has them, otherwise from the scan (§6.5). Ranges of objects that live in an object
  stream point into the scan's `GtPdfiDecodedStream` of that object stream (f6), even when the effective value of the object stream
  itself comes from the backend.
- **Trailer and pages**: with a backend layer, the trailer is the manifest trailer and the pages are the manifest pages in order — page N
  is the manifest's `pages[N-1].file` (`pages/NNNN.json`), its object is that file's `objectNum`. Without a backend layer, the trailer is the trailer of the last revision (the
  xref stream dictionary when that revision uses one; `/Prev` trailers are not merged) and the pages are found by walking `/Root /Pages
  /Kids` depth-first in the effective table. The "Object tree" view starts at that trailer. A page in `failedPages` is a `GtPdfiPage`
  whose object is the page found at that index by the page-tree walk (or `GtPdfiMissingObject`), with no sources and a `GtPdfiBackendFailedFinding`.
- **Inheritable page attributes** (PDF 32000-1 §7.7.3.4): `/Resources`, `/MediaBox`, `/CropBox`, `/Rotate` — a page uses its own value,
  or the nearest ancestor's in the page tree; `/CropBox` defaults to the media box, `/Rotate` to 0.
- **Annotations**: the page's annotations are its `/Annots` entries in order, with or without a backend layer. A reference gives the
  referenced object (a reference to a missing object gives nothing); a dictionary written directly in the array gives a
  `GtPdfiDirectAnnotation`, which has no object of its own: its object is the page's and its range is the dictionary's (f17); other
  values give nothing. Each annotation knows its position in `/Annots` (`annotsIndex`). MuPDF does not report every annotation (it
  lists no links, f14), so the dump only adds what it rendered: an annotation with the `annotsIndex` of an `annotation` or `widget`
  source of the page dump takes its kind and appearance from that source (`appearanceObjectNum`). Any other annotation has the kind
  `widget` for `/Subtype /Widget` and `annotation` otherwise, and its appearance is chosen as in §4.1. A page whose dump failed takes its
  annotations the same way. Each annotation or widget source is rendered with the page's annotation of the same `annotsIndex` (§7.5).
- `GtPdfiPage` (number, object, boxes as `GtPdfiRect`s, rotation, resources, annotations, page dump, rendering or `GtPdfiNoRendering`;
  content sources from phase 2).
- `GtPdfiResources` (fonts, XObjects, ExtGStates, colour spaces, patterns, shadings, properties); it knows which page-tree node supplied
  the `/Resources` dictionary (PDF inherits it as a whole, not entry by entry).
- Fonts: `GtPdfiFont` (abstract) → `GtPdfiSimpleFont` (`/Subtype` Type1, TrueType, MMType1, Type3 kept as data), `GtPdfiType0Font`,
  `GtPdfiCIDFont` (a descendant font of a Type0 font, `/Subtype` CIDFontType0 or CIDFontType2 kept as data; a Type0 font knows its
  descendant); null object `GtPdfiMissingFont`. In phase 2 simple and Type0 fonts answer their `GtPdfiCodespace` (§7.3); a Type0
  font takes its widths (`/W`, `/DW`) from its descendant; a CIDFont is never used directly by `Tf`. Every font also answers its
  text map (§7.8).
- XObjects: `GtPdfiImageXObject`, `GtPdfiFormXObject`; null object `GtPdfiMissingXObject`.
- `GtPdfiAnnotation` (object, dictionary, annotsIndex, subtype as data, flags, rect, appearance `GtPdfiFormXObject` or
  `GtPdfiNoAppearance`, `isHidden`) and its subclass `GtPdfiDirectAnnotation` (a dictionary written directly in `/Annots`).
- Geometry values (phase 1): `GtPdfiRect`, `GtPdfiMatrix`, `GtPdfiPoint` (or Pharo `Point`, your choice).

### 5.6 Content (phase 2)
- `GtPdfiContentSource` (abstract): `GtPdfiPageContents`, `GtPdfiFormContents`, `GtPdfiAppearanceContents`.
  Each has decoded bytes, resources, operations, block tree.
- `GtPdfiContentTokenizer`; `GtPdfiOperation` (index, operator, operands as `GtPdfiValue`s, range, source). From phase 5 on, every
  operation is an instance of the operation type its operator names (§14.2); `GtPdfiOperation` stays the superclass of all of them and
  the class of the generic operations.
- Operators (§7.2): abstract `GtPdfiOperator` with one subclass per family; `GtPdfiUnknownOperator` for tokens not in the vocabulary.
- Blocks: `GtPdfiBlock` (abstract) → `GtPdfiSaveBlock` (q…Q), `GtPdfiTextBlock` (BT…ET), `GtPdfiMarkedContentBlock` (BMC/BDC…EMC),
  `GtPdfiCompatibilityBlock` (BX…EX); `GtPdfiFormInvocation` (a `Do` of a form: the operation plus the nested `GtPdfiFormContents`).
  Blocks must nest. A closer that does not match the innermost open block (e.g. `EMC` inside `q` in `BDC q EMC Q`), or that has no open
  block at all, stays a plain operation in the tree; blocks still open at the end of a source are closed there. A source with such
  closers or open blocks raises one `GtPdfiUnbalancedBlockFinding` with their count, subject the first of them (real files interleave
  marked content and `q`…`Q` thousands of times). Form invocations nest at most 10 levels deep: a deeper `Do` (e.g. a form that invokes
  itself) is not expanded and raises `GtPdfiUnsupportedFeatureFinding`. A `Do` that names a missing XObject raises
  `GtPdfiUnresolvedResourceFinding` here.
- `GtPdfiCodespace`; `GtPdfiGraphicsState` and `GtPdfiContentInterpreter` (§7.4).

### 5.7 Rendering and attribution (phase 3)
The events, glyphs, paths and rasters already exist from phase 1 (§5.4); phase 3 relates them to operations.
- `GtPdfiRendering` (page, backend name and version, raster of the page dump, source renderings).
- `GtPdfiSourceRendering` (its `GtPdfiSourceDump`, the content source or annotation, the attribution).
- `GtPdfiUnitKind` (value object compared by equality, holding one name from the fixed set `fillPath`, `strokePath`, `clipPath`,
  `clipStrokePath`, `glyph:fill`, `glyph:stroke`, `glyph:clip`, `glyph:clipStroke`, `glyph:invisible`, `image`, `imageMask`,
  `clipImageMask`, `shading`, `popClip`; one class-side constructor per name), `GtPdfiExpectedUnit` (kind, owner), `GtPdfiActualUnit` (kind, event, glyph or none),
  `GtPdfiAttribution` (matched pairs, unattributed actual units, unrendered expected units).
- Owners: a `GtPdfiOperation`, or a `GtPdfiContentSource` (page crop clip, appearance invocation, unbalanced `q`); `GtPdfiNoOwner` for unattributed units.
- `GtPdfiArea` (union of rects in device space) and `GtPdfiNoArea` — used here for unit areas (§7.7) and in phase 4.
- `GtPdfiPointQuery` (the answer to "what is at this point": owners of units whose area contains it, topmost — last drawn — first).

### 5.8 Diff (phase 4)
- `GtPdfiDocumentDiff` (documents, noise rules, object diff, page diffs).
- `GtPdfiNoiseRule` (abstract) with one subclass per rule in §8.1; `GtPdfiNoiseRule defaultRules`.
- `GtPdfiObjectDiff` with `GtPdfiPathDifference` entries (path, `GtPdfiAddedValue`/`GtPdfiRemovedValue`/`GtPdfiChangedValue`).
- `GtPdfiPageDiff`; `GtPdfiMissingPageDiff` when a page exists on one side only.
- `GtPdfiContentDiff` with block changes: `GtPdfiSameBlock`, `GtPdfiMovedBlock`, `GtPdfiDeletedBlock`, `GtPdfiInsertedBlock`,
  `GtPdfiChangedBlock` (with operation changes `GtPdfiSameOperation`, `GtPdfiDeletedOperation`, `GtPdfiInsertedOperation`, `GtPdfiChangedOperation`).
- `GtPdfiPixelDiff` (differing cells) and `GtPdfiNoPixelDiff`.

### 5.10 Operation types and typed changes (phase 5)
The classes of §14: the operation types of §14.2; `GtPdfiShownCharacter`; the typed changes `GtPdfiChangedTextShowingOperation`,
`GtPdfiChangedTextPositioningOperation`, `GtPdfiChangedColorOperation`, `GtPdfiChangedFontOperation`; `GtPdfiCharacterChange`;
`GtPdfiChangeCategory`; the null object `GtPdfiNoBlock` (new) and `GtPdfiNoFormInvocation` (exists since phase 3, D-028; phase 5 gives
it the explanatory view of §14.4 and uses it also for image and missing-XObject `Do`s, D-047).

### 5.9 Findings (§9)
- `GtPdfiFinding` (abstract: severity, subject object, range or `GtPdfiNoRange`, description) and one subclass per catalog entry.
- Severities as classes: `GtPdfiError`, `GtPdfiWarning`, `GtPdfiInfo`.

---

## 6. Byte scan rules (phase 1)

`GtPdfiScanner` works on the bytes alone and never fails: whatever it cannot recognize becomes a segment and a finding.
It is a **sequential** scan: it reads the file from start to end and recognizes one top-level construct at a time, so nothing inside an
object (in particular nothing inside stream data) is ever taken for a header, an `xref` or a `%%EOF`. `reference/anatomy.py` implements
rules 1–10, with these simplifications (none of them matters for any fixture): it parses dictionaries with regular
expressions instead of a COS parser, it has no `/XRefStm` handling, it does not detect malformed objects, and it does not treat
`stream` without an EOL as a stream. On all fixtures its segments cover every byte exactly once; f6 and f9 exercise rules 6, 7 and the
compressed-entry check. None of the simplifications matters for any corpus document either (none has `/XRefStm`, a malformed object
or `stream` without an EOL), and on all 22 corpus PDFs the segments cover every byte exactly once. Three corpus documents use object
streams and xref streams: `c08-xref-streams.pdf` (two revisions of xref streams, 7 + 1 compressed entries, a free entry and missing
object numbers) and `p2-watermark-background.pdf` / `p2-watermark-foreground.pdf` (6 compressed entries each); all 20 compressed
entries are consistent, so the corpus exercises rules 6, 7 and the compressed-entry check over several revisions.

Whitespace below means the PDF whitespace bytes (space, tab, CR, LF, FF, NUL); an end-of-line (EOL) is CRLF, LF or CR.

1. **Header**: `%PDF-x.y` at offset 0. If found later within the first 1024 bytes, the bytes before it are an unrecognized segment
   (+ `GtPdfiUnrecognizedBytesFinding`). If not found, the version is `GtPdfiNoVersion`, the scan reports `GtPdfiMissingHeaderFinding`,
   and scanning starts at offset 0 with rule 2. The **header segment** runs from `%PDF` to the end of its line including the EOL, plus
   every directly following comment line (a line starting with `%` that is not `%%EOF`) with its EOL.
2. **Top-level loop** — at the current position, the first rule that applies:
   - whitespace or a comment (`%` to the end of the line, not `%%EOF`) → a **whitespace segment** covering the maximal run of
     whitespace and comments (comments are whitespace in PDF syntax);
   - `%%EOF` → an **EOF segment** of exactly those 5 bytes;
   - `<num> <gen> obj` followed by whitespace or a delimiter → an **object segment** from the first digit to the end of the `endobj`
     keyword (rule 3);
   - `xref` followed by whitespace → an **xref table segment** from `xref` to the end of the EOL of its last row (rule 4);
   - `trailer` → a **trailer segment** from `trailer` to the end of the dictionary's closing `>>`;
   - `startxref`, whitespace, digits → a **startxref segment** from `startxref` to the end of the digits;
   - anything else → an **unrecognized segment** (+ `GtPdfiUnrecognizedBytesFinding`) up to the next line start (a position right after
     CR or LF) where an object header, `xref`, `trailer`, `startxref` or `%%EOF` begins, or to the end of the file. Whitespace and
     comments do not end it.
3. **Objects**: parse the value with `GtPdfiObjectParser` (full COS syntax: comments, literal strings with escapes and nesting (an unescaped EOL stays as written: CR LF is two bytes, as MuPDF 1.25 reads it (§4.3 item 15), although
   PDF 32000-1 §7.3.4.2 reads CR and CR LF as one LF; f16), hex strings
   with whitespace and odd digit count, names with `#xx` escapes, numbers like `-.5` and `4.`, arrays, dictionaries, `R` references,
   `true`/`false`/`null`). Streams: after the dictionary, `stream` followed by CRLF or LF (CR alone, or no EOL at all, is accepted with
   `GtPdfiNonStandardStreamEolFinding`); the data starts after that EOL and its length is `/Length`. An indirect `/Length` is resolved
   to the definition of that object nearest **before** the stream object in the file, or, if there is none, the first one after it.
   After the data, optional whitespace and then `endstream` must follow; otherwise use the **first `endstream` after the start of the
   data** (not after start + `/Length`: in a file whose line ends were all converted to CR, `/Length` is too long) as the end of the data — without
   the one EOL (CRLF, LF or CR) directly before that `endstream` — and report `GtPdfiStreamLengthFinding`. A missing or unresolvable `/Length` is handled the same way. After the value (or
   `endstream`), optional whitespace and `endobj` end the object. Malformed objects (`GtPdfiMalformedObjectFinding`, subject the
   object segment): bytes other than whitespace between the value and `endobj` are kept inside the object segment; if no `endobj`
   comes before the next line start where another top-level construct begins, the object segment ends after its value (or after
   `endstream`).
4. **Xref tables**: after `xref`, subsections `first count` (each on its own line), then rows: 10 digits, space, 5 digits, space, `n` or `f`,
   then an EOL, matched **longest first**: `" \r\n"`, then `" \r"`, `" \n"`, `"\r\n"`, then `"\r"`, `"\n"`. Standard (20-byte rows):
   `" \r"`, `" \n"`, `"\r\n"`; the others are accepted with one `GtPdfiNonStandardXrefRowFinding` per section. A trailer `/XRefStm`
   offset: read that xref stream as part of the same revision (no finding).
5. **Stream decoding**: the scanner decodes **every** stream whose `/Filter` is absent, `/FlateDecode`, or a one-element array
   `[/FlateDecode]` (`(ZLibReadStream on: aByteArray) upToEnd`, Pharo's Compression package). `/DecodeParms` (a dictionary, or a one-element array holding one) with `/Predictor` 1 (none)
   or 10–15 (PNG: every row starts with its filter type — 0 None, 1 Sub, 2 Up, 3 Average, 4 Paeth) using `/Columns`, `/Colors`,
   `/BitsPerComponent` (defaults 1, 1, 8; bytes per pixel = max(1, colors × bits / 8), row length = ⌈columns × colors × bits / 8⌉).
   Other filters, filter chains of two or more, and other predictor values (2–9, above 15) give `GtPdfiUndecodedStream` with the reason
   and one `GtPdfiUnsupportedFeatureFinding` per document and filter name (or predictor value). A Flate failure (any `Error` signalled
   while decoding, e.g. `Unknown compression method` for data that is not zlib, and also the resumable `CRCError` signalled for a
   missing or wrong Adler-32 checksum — do not resume it) gives `GtPdfiUndecodedStream` and `GtPdfiStreamDecodeFailedFinding`.
6. **Xref streams**: object segments whose dictionary has `/Type /XRef`: decode (rule 5), use `/W`, `/Index` (default `[0 /Size]`),
   `/Size`, `/Prev`. A field of width 0 takes its default: field 1 (type) = 1, fields 2 and 3 = 0.
7. **Object streams**: objects with `/Type /ObjStm`: decode, read `/N` pairs `num offset` from the start, objects start at
   `/First + offset`. Their ranges are in the `GtPdfiDecodedStream` of the object stream, from `/First + offset` to the start of the next
   object (or the end of the decoded data), without trailing whitespace; they belong to the revision of the object stream.
   They are objects but not segments.
8. **Revisions**: revision *i* covers the segments after the previous EOF segment (or from offset 0) up to and including the *i*-th EOF
   segment; segments after the last EOF segment belong to no revision. A file without any EOF segment is one revision covering the whole
   file, with `GtPdfiMissingEofFinding`.
   **Linearized files** (ISO 32000-1 Annex F): a file is linearized when its first object segment in file order has a dictionary with the
   key `/Linearized`. Its first EOF segment ends the first-page section (the linearization dictionary, the first-page xref and its
   trailer), not a revision: revision 1 goes on to the next EOF segment. Later EOF segments end revisions as usual (an incremental
   update of a linearized file). f13.
9. **Checks** — "object header" means an object segment found by the sequential scan (rule 2), in any revision:
   - an in-use entry's declared offset must be the start of an object segment with the same number and generation → otherwise
     `GtPdfiXrefOffsetDriftFinding` (subject: the entry; it reports the declared offset and the offsets of that object's segments);
   - an in-use entry at offset 0 (`0000000000 65536 n`: iText 2 writes deleted objects so, and MuPDF lists them as missing) is free
     and is not checked; each section with such entries raises one `GtPdfiZeroOffsetXrefEntryFinding` (subject the section, f19);
   - a compressed entry's object stream must exist and contain that object at the given index → otherwise `GtPdfiXrefOffsetDriftFinding`;
   - each `startxref` value and each `/Prev` must be the start of an xref table segment or of an xref stream object segment →
     otherwise `GtPdfiStartxrefMismatchFinding` (one per bad `startxref`, subject the startxref segment; one per bad `/Prev`, subject the section).
     In a linearized file the first `startxref`, the first-page section's, is not checked: readers ignore it and writers often write 0 (f13).
   The same object number defined in two revisions is normal (f3) and is not a finding.
10. **Effective scanned table**: built from the object segments and object-stream objects (not from xref offsets, which may be wrong):
    for each object number, the last definition in revision order (within a revision, in file order; objects in an object stream take the
    position of the object stream; objects after the last `%%EOF`, which belong to no revision, come after all revisions). A number whose
    most recent xref entry (in the latest revision whose xref mentions it) is free is removed; within a revision, xref stream entries
    override xref table entries (in hybrid files the table marks compressed objects free and the `/XRefStm` stream gives them).
11. If the trailer has `/Encrypt`, do not decode streams other than xref streams (they are never encrypted, PDF 32000-1 §7.6.1); report
    `GtPdfiUnsupportedFeatureFinding` (encryption).

---

## 7. Content, attribution and areas

### 7.1 Tokenizer (phase 2)
- Input: decoded bytes of a content source. Page contents with several streams: concatenate the decoded streams with one LF
  between them; every operation range maps back to its stream object and offset (an operation spanning two streams belongs to
  the first and raises no finding: PDF 32000-1 §7.8.2 lets a page split its contents at any token boundary).
- An operation's range runs from the start of its first operand (or of the operator when it has none) to the end of the operator
  token; for `BI` to the end of `EI`. Bytes that cannot be parsed (an unterminated string, a stray `)`) give one
  `GtPdfiContentSyntaxFinding` (subject: the content source) and are skipped up to the position where parsing failed (at least one
  byte); pending operands are kept (D-018).
- Tokens as in §6.3 plus operators: any other regular-character sequence. Operands accumulate until an operator. `true`, `false`
  and `null` are operands; content streams have no references, so `R` is an operator token (an unknown operator).
- Inline images: `BI` <dictionary entries> `ID` <one whitespace byte> <binary data> <whitespace> `EI`, where `EI` must be preceded by
  whitespace and followed by whitespace or the end of the data. The whole `BI…EI` is one operation `BI` whose operands are the
  dictionary entries in order (keys as names, values as values) followed by the binary data as a `GtPdfiString`. Fixture f10 has an
  inline image and an inline image mask; corpus `c05-images.pdf` has inline images whose values are arrays (`/D [1 0]`,
  `/F [/A85 /Fl]`), an array holding `null` and a dictionary (`/DP`), and an array holding a hex string (`/CS [/I /RGB 1 <…>]`).
- Operands left over at the end of a source → `GtPdfiContentSyntaxFinding`.
- Resources: page contents use the page's (inherited) `/Resources`; a form uses its own `/Resources`, or the invoker's if absent;
  an appearance uses its own `/Resources` or none.

### 7.2 Operator families (phase 2)
One class per family; operators of a family share the family's parameters. **Where operators differ in behaviour (their effect on the
graphics state, e.g. `q`, `Q` and `cm`), that difference is expressed by polymorphism** — a subclass of the family per operator with a
different effect (e.g. `GtPdfiSaveOperator`, `GtPdfiRestoreOperator`, `GtPdfiConcatenateMatrixOperator` under the special graphics
state family), or an effect strategy object per operator. Never store a selector to `perform:` or a block as an operator's behaviour. The vocabulary is the schema's
`operatorName` enum plus `SC`, `sc`, `gs` and `BI` (operators MuPDF never reports). Families: general graphics state (`w J j M d ri i gs`), special graphics state (`q Q cm`),
path construction (`m l c v y h re`), path painting (`S s f F f* B B* b b* n`; parameters: fills, strokes, even-odd, closes),
clipping (`W W*`), text object (`BT ET`), text state (`Tc Tw Tz TL Tf Tr Ts`), text positioning (`Td TD Tm T*`),
text showing (`Tj TJ ' "`), Type3 (`d0 d1`), colour (`CS cs SC SCN sc scn G g RG rg K k`), shading (`sh`), inline image (`BI`),
XObject (`Do`), marked content (`MP DP BMC BDC EMC`), compatibility (`BX EX`). Anything else → `GtPdfiUnknownOperator`.

### 7.3 Codespace (phase 2)
- Simple fonts: one byte per code.
- Type0 fonts: `/Encoding` `Identity-H`/`Identity-V` → one 2-byte range `<0000>-<FFFF>`; another predefined name → same range plus
  `GtPdfiUnsupportedFeatureFinding`; an embedded CMap stream → the `<lo> <hi>` pairs between `begincodespacerange` and
  `endcodespacerange` (there may be several blocks and **mixed widths**, e.g. `<20>-<7F>` and `<0000>-<1FFF>` in one CMap).
- Splitting a string into codes (PDF 32000-1 §9.7.6.2): at each position try code lengths in increasing order; a code of length n
  matches a range of length n when every byte lies between the range's low and high byte at that position; the first match wins.
  If nothing matches, consume one byte as one code.
- An embedded CMap without any codespace range → the 2-byte range `<0000>-<FFFF>` plus `GtPdfiUnsupportedFeatureFinding`.
- Missing font resource, or a show operator before any `Tf` → treat as a simple font (one byte per code) and report one
  `GtPdfiUnresolvedResourceFinding` per source.

### 7.4 Graphics state (phase 2)
`GtPdfiContentInterpreter` answers the state before and after every operation: CTM, line width/cap/join/miter/dash, stroke and fill
colour space and colour, font and size, text matrix and line matrix, character and word spacing, horizontal scaling, leading,
rise, render mode, and clip depth. `q` saves and `Q` restores the whole state, including font and render mode. `gs` updates the fields
its ExtGState sets (`/LW`, `/LC`, `/LJ`, `/ML`, `/D`, `/Font`) and ignores the others. A form starts with the invoker's state at the `Do`
(CTM = form `/Matrix` × invoker CTM), and the invoker's state is unchanged after it. An appearance starts from the initial state with the
CTM of PDF 32000-1 §12.5.5 (the appearance `/BBox`, transformed by its `/Matrix`, mapped onto the annotation `/Rect`).
Text-matrix advance after a show operator uses glyph widths (`/Widths` with `/FirstChar`; Type0 `/W` and `/DW` of its descendant,
default 1000). When a width is unknown (e.g. standard-14 fonts without `/Widths`), that glyph advances by 0 and the state after the
operation is marked approximate (`isApproximate`); later states stay approximate until `BT` or `Tm` sets the text matrix again.

### 7.5 Attribution (phase 3)
Attribution matches **expected units** (from our operations) with **actual units** (from the backend events) per source.

Expected units — walk the operations of the source in order, with the §7.4 state and a stack of clip counters (one per `q` level,
starting with one):
- `q`: push a counter 0. `Q`: pop it and expect that many `popClip` units, owned by the `Q`. A `Q` with no matching `q` (only the base
  counter left) expects nothing (the block structure of phase 2 has already reported it with `GtPdfiUnbalancedBlockFinding`).
- `W`, `W*`: mark a pending clip.
- painting: `f F f*` → `fillPath`; `S s` → `strokePath`; `B B* b b*` → `fillPath` then `strokePath`; `n` → nothing. Then, if a clip
  is pending: one `clipPath` unit (same owner), increment the current counter, clear the pending clip.
- `Tj TJ ' "`: for each string operand (`TJ`: the strings of its array; `'` and `"`: the last operand), one glyph per code (§7.3,
  with the current font), added to the current **text run** with the current render mode. MuPDF paints the glyphs of a run together.
  A run ends at `ET`, at a `Tr` that changes the render mode (one that keeps it keeps the run), before every other operation except
  `Tj TJ ' " Td TD Tm T* Tc Tw Tz TL Tf Ts q i`, and at the end of the source. An ended run expects, for each paint of its render
  mode in this order, one glyph unit per glyph, owned by the operation that showed it: 0 fill; 1 stroke; 2 fill, stroke;
  3 invisible; 4 fill, clip; 5 stroke, clip; 6 fill, stroke, clip; 7 clip. A run with a clip (modes 4–7) increments the current
  counter once (f15).
- `sh` → `shading`. `BI` → `imageMask` if its dictionary has `/IM true` or `/ImageMask true`, else `image`.
- `Do`: resolve the XObject. Image → `imageMask` if `/ImageMask true`, else `image`; a **masked image** — its `/SMask` is a stream,
  or its `/Mask` is a stream (a stencil mask) — expects `clipImageMask`, then that `image` (or `imageMask`), then `popClip`, all
  three owned by the `Do` (MuPDF clips by the mask first); a `/Mask` array (colour-key masking) stays one `image` unit (`c05`).
  Form → a `clipPath` unit owned by the `Do`,
  then the form's expected units (recursively, with the inherited state, through the phase-2 form invocations; a `Do` that phase 2 did
  not expand gives nothing), then a `popClip` owned by the `Do`. Missing XObject → nothing (phase 2 has reported it).
- At the end of the source: one `popClip` per clip still counted **on any level** — clips set outside any `q` (the base counter) and
  clips of unbalanced `q`s — owned by the source (as `reference/attribute.py` does).
- **Page contents**: if the page's (inherited) `/CropBox` exists and differs numerically from `/MediaBox`, add a `clipPath` before
  everything and a `popClip` after everything, both owned by the page contents source.
- **Annotation or widget sources**: if the annotation is hidden (`/F` has bit 2 = Hidden or bit 6 = NoView, values 2 and 32) → no
  units (its `GtPdfiHiddenAnnotationFinding` already exists from phase 1). Else if `appearanceObjectNum` is not null → the appearance is invoked like a form:
  `clipPath`, the appearance's units, `popClip` — clip units owned by the appearance source. Else → no expected units; every actual
  unit of this source is unattributed, and **if the source has at least one event** the annotation gets
  `GtPdfiSynthesizedAppearanceFinding` (Info) — an annotation without appearance and without events renders nothing and gets no
  finding.

Actual units — walk the events in order: a text event gives one unit per glyph, kind `glyph` + its mode, except for glyphs with gid −1
(`GtPdfiCharacterContinuation`s): when `/ToUnicode` maps one code to several characters, MuPDF reports the code as one glyph and one
gid −1 glyph per extra character, at the same origin. Such a glyph continues the text of the glyph before it, has no area and is no unit
(f12; counting it would shift the owners of every later glyph); a `popClip` marker gives
`popClip`; other markers give no unit (they still appear in views); every other event gives one unit of its kind.

Alignment — run Myers (§8.3) on the two sequences of unit kinds. Matched pairs give each actual unit its owner. Unmatched actual units
are unattributed (`GtPdfiUnattributedEventsFinding`, one per source with a count); unmatched expected units are unrendered
(`GtPdfiUnrenderedOperationsFinding`, one per source with a count).

Facts this must reproduce: every fixture fully attributed; the `unattributedUnits` of every corpus source in `corpus/corpus-facts.json`.
Corpus totals (the 22 documents of `corpus-facts.json`): 8 098 actual units, 0 unrendered, 28 unattributed in two sources, both
synthesized appearances — `c07-annotations.pdf` widget 14 (a text field without `/AP`) 21 and widget 24 (an unsigned signature
without `/AP`; MuPDF draws a "SIGN" tag) 7. `reference/attribute.py` implements exactly these rules.

### 7.6 Operator cross-check (phase 2)
For every page: take the tokenized page-contents operations (not forms); rename `SC`→`SCN`, `sc`→`scn`; replace a `gs` by one `d`
when its ExtGState has `/D` as a two-item array (the §7.4 test), and drop every other `gs`; drop `"` (§4.3: the extractor never
reports it); drop operators not in the schema's `operatorName` enum (this drops `BI` and unknown operators); drop `Do` whose XObject
is not an image. The resulting names must equal the dump's `operatorNames`; otherwise `GtPdfiOperatorCrossCheckFinding` with the index
of the first difference. Fact: 0 differences on all fixtures and on all 33 corpus pages (`c13-double-quote.pdf` has `"`,
`c14-extgstate.pdf` has two ExtGStates with `/D` and one with only `/Font`).

### 7.7 Areas (phase 3)
- Path events, image events, image-mask events: their `bbox`.
- A glyph: the glyph-space rectangle x ∈ [0, `advance`], y ∈ [−0.2, 0.8], transformed by its `trm`; the area is the bounding box of the
  four transformed corners. Example: f2's `H` (`trm` [12 0 0 −12 20 50], advance 0.722) → [20, 40.4, 28.664, 52.4].
- A text event: the union of its glyph areas. A shading event: the page `bounds` (MuPDF does not report the shaded area).
- Markers have no area. The area of an owner = union of the areas of the actual units matched to it.
- Point query: only matched units count (an unattributed unit has no owner to answer, D-029); a unit is hit when its area contains the point; owners are listed topmost first (last emitted unit first), each once.

### 7.8 Text from fonts (phase 7)
The text of a shown code comes from its font alone (PDF 32000-1 §9.10.2), so that changed text can be read without a backend. The
rules are what mutool 1.25.0 does; `reference/text.py` implements them, and `text-encodings.json` holds their tables.
1. **`/ToUnicode`** (any font, when the entry is a stream): tokenize its decoded bytes with `GtPdfiContentTokenizer`, as for codespace
   ranges (§7.3). Read the operands of every `endbfchar` operation in pairs `<source> <destination>`, and of every `endbfrange`
   operation in triples `<low> <high> <destination>`. Other operators (`usecmap`, `begincidrange`, …) are ignored.
   - A source is matched by its **value**: its bytes read as an unsigned big-endian integer, whatever their number. So `<0045>` maps
     the 1-byte code `45` (f20). A later entry replaces an earlier one with the same value.
   - A destination is UTF-16BE: two bytes per unit, a surrogate pair is one character, an unpaired surrogate is U+FFFD. It can hold
     several characters (`<00660069>` gives `fi`). An empty destination, or one with an odd number of bytes, is no entry: the code
     falls through to rule 2 (f20 `<44>`).
   - `endbfrange` with a string destination: the code `low + k` maps to the destination whose **last unit** is increased by k, modulo
     65536 (`<70> <72> <00FE>` gives U+00FE, U+00FF, U+0100). With an array destination: the k-th string of the array; none when the
     array is shorter or that item is not a string. A range of more than 65 536 codes is ignored.
2. **Encoding** (simple fonts only, for a 1-byte code that rule 1 does not map):
   - The **base encoding** is the one that `/Encoding` names, or that the `/BaseEncoding` of an `/Encoding` dictionary names:
     `WinAnsiEncoding`, `MacRomanEncoding` or `StandardEncoding`. Any other name is no base encoding. Without either entry (no
     `/Encoding`, or a dictionary without `/BaseEncoding`), a Type1 or MMType1 font whose `/BaseFont`, after a subset prefix such as
     `ABCDEF+`, is not `Symbol` or `ZapfDingbats` uses `StandardEncoding`. Every other font has no base encoding: TrueType and Type3
     fonts, and Symbol and ZapfDingbats, keep their built-in encodings in the font program (f21 `/F5`, `/F6`).
   - The texts of the base encodings are the tables `encodings` of `text-encodings.json`: 256 entries each, `null` for no text. They
     are PDF 32000-1 Annex D as MuPDF applies it. WinAnsi gives `•` for its unused codes 7F, 81, 8D, 8F, 90 and 9D, and a space and a
     hyphen for A0 and AD. MacRoman gives the StandardEncoding text for the codes Annex D leaves free in MacRoman. Codes below 20 have no
     text.
   - `/Differences` (an array of integers and names) change the base encoding. An integer sets the next code; each name maps that
     code, and the code after it comes next. A name is read up to its first `.` (`eacute.sc` is `eacute`). Its text is the one in the
     table `names` of `text-encodings.json` (the 229 names of the standard Latin character set). A name `uniXXXX` or `uXXXX`, with
     exactly four hex digits in either case and not a surrogate, gives that character. Any other name leaves the code **without
     text**, also when the base encoding had one (f21 `f_i`, `square`).
3. A Type0 font uses only rule 1: a code its CMap does not map has no text (f20 `<0047>`). A missing font (§7.3) gives no text.

Model: every font answers its `textMap`, built when the font is created:
- `GtPdfiCMapTextMap` (rule 1);
- `GtPdfiEncodingTextMap` (rule 2);
- `GtPdfiFallbackTextMap` (rule 1, then rule 2, for a simple font with `/ToUnicode`);
- the null object `GtPdfiNoTextMap`.

A text map answers `textOf: aCode` with a `GtPdfiCodeText` or the null object `GtPdfiNoCodeText`. A `GtPdfiCodeText` holds the code
value, the text as a `String` and its origin: `ToUnicode`, the name of the base encoding, or `Differences`. A text map also answers
`codeTexts`, all its entries sorted by code value. The tables are literal class-side methods of `GtPdfiTextEncodings`; the image never
reads `text-encodings.json`, and an example checks that the two are equal.

**Agreement with MuPDF.** Wherever a font gives a code a text and the code's glyph unit is matched to a glyph (§7.5), the text equals
MuPDF's: the glyph's `unicode`, followed by those of its character continuations. `GtPdfiDocument>>textAgreement` checks this: it
answers a `GtPdfiTextAgreement`, which counts the matched glyph units it compared and holds a `GtPdfiTextMismatch` (the expected
glyph unit, the font's text, MuPDF's text) for each difference. Both have Summary views, the agreement also a Mismatches view. Facts (`reference/text.py`): 0 differences over the
fixtures (195 codes compared) and over the 22 corpus documents (7 785 compared; 8 codes without text, in the CID fonts of
`c02-text.pdf`, which have no `/ToUnicode`).

### 7.9 Memory (phase 7)
How big the object graph of a document, a page or a diff is, and where the space goes. A deep-traversal library is too slow for
this: DeepTraverser's `DTObjectGraphTraversal` walks only about 11 000 objects per second, and a document of a few hundred
pages with a mutool backend has millions of objects.

**The walk** (`GtPdfiMemoryWalk`):
- It is depth-first, with an explicit stack and one `IdentitySet` of visited objects. Nothing else is kept per object.
- It counts every object it reaches once, with `sizeInMemory`, per class. It does not count immediates, `nil`, `true`, `false`,
  classes and symbols, which the image shares.
- It enters an object (reads its slots with `instVarAt:` and its indexed fields with `basicAt:`) only when its class is in a package
  whose name starts with `GtPdfi`, or is one of `Array`, `OrderedCollection`, `SortedCollection`, `Dictionary`, `IdentityDictionary`,
  `Set`, `IdentitySet`, `Bag`, `Association`, `Point`, `Rectangle`, `Interval`. Other objects (a `FileReference`, a string, a byte
  array, a number) are counted but not entered.
- A walk may be given **stops**: objects that it neither counts nor enters, because another part counts them.

**Parts**, walked in this order with one shared visited set, so that each object is counted in the first part that reaches it. The
**boundaries** of a document are its pages, page dumps, renderings with their source renderings, rasters and its dump; every walk stops at the boundaries that
are not its own roots.

| Part | Source | Roots |
|---|---|---|
| Document | object model | the document (scan, object tables, structure, fonts, findings) |
| Rasters | PNG rasters | the raster of every page dump (`GtPdfiRaster` and its PNG bytes) |
| Backend objects | other mutool data | the dump (manifest, backend object table, streams) |
| Page contents | object model | each page (contents, operations, graphics states, annotations) |
| Glyphs | mutool glyphs | the events with glyphs of each page dump (text events, glyphs, their matrices and strings) |
| Other backend events | other mutool data | each page dump (sources, path, image and marker events) |
| Attribution | other mutool data | each page rendering (units, matches, areas) |

Without a backend the mutool parts and the rasters hold only their null objects.

**Measurement** (`GtPdfiMemoryMeasurement`): the parts, walked completely (about 190 000 objects per second, so a document with millions of objects takes
less than a minute). The measurement of a page first walks its document's Document and Backend objects parts without counting them, and then
shows the page's own Rasters, Page contents, Glyphs, Other backend events and Attribution parts.

**Estimate** (`GtPdfiMemoryEstimate`):
- **Walked completely:** the Document, Rasters and Backend objects parts. They have few objects, and the rasters are exact this way.
- **Walked on a sample:** the four page parts. The sample is every page when there are at most 8. Otherwise it is 8 pages spread
  evenly, the first and the last included: index `1 + (i × (n − 1) / 7) rounded` for i from 0 to 7.
- **Scaled:** each sampled page part, class counts included, by its total weight / its sampled weight. The weights of a page are
  collection sizes, so no walk: Page contents operations + 1; Glyphs events with glyphs + glyphs + 1; Other backend events the
  other events + sources + 1; Attribution glyphs + events + 1.
- **Accuracy:** on a document of a few hundred pages with a mutool backend, the estimate took less than a second, its totals
  were within 3 % of the measurement and each part within 8 %; the measurement took less than a minute.

**Diff**:
- The documents A and B contribute the parts of their estimate (or measurement), prefixed `A: ` and `B: `.
- A part Diff (source `diff`) holds the diff's own objects: object diff, page diffs, diff blocks, operation changes, change categories
  and pixel diffs.
- The Diff part is walked after a walk that does not count both documents' Document parts. It stops at both documents, their
  boundaries, their pages' content sources and their pages' operations.

**API:** `memoryEstimate` and `memoryMeasurement` on `GtPdfiDocument`, `GtPdfiPage` (both answer the page's measurement) and
`GtPdfiDocumentDiff`.

---

## 8. Diff rules (phase 4)

### 8.1 Noise rules (default set, each a class)
Trailer `/ID`; Info dictionary `/CreationDate`, `/ModDate`, `/Producer`, `/Creator`; the content of `/Type /Metadata` streams.
A diff with a noise rule omitted reports those differences.

### 8.2 Object diff
- Walk both documents from the trailer, following references. Paths: dictionary keys joined with `/`, array indexes appended as
  `[i]`, a stream's content as `#stream`; e.g. `trailer/Root/Pages/Kids[0]/Resources/Font/F1/BaseFont`.
- Visit each object once per document. When an object is reached again, record only "same object as <first path>" and do not
  descend. If one side records "same object as P" and the other side does not, or records a different P, that is a
  `GtPdfiChangedValue` (sharing changed) and neither side is descended further at that path.
- Do not descend into `/Parent` and `/P`; skip `/Contents` of page dictionaries (`/Type /Page`) entirely (pages' content is compared by
  the content diff, §8.4).
- References are followed transparently: a reference on one side and a direct value on the other are compared by the referenced value
  (indirection itself is not a difference). Object numbers are never compared.
- Compare kinds and values, kinds first: an integer and a real are different kinds, so `1` against `1.0` is a change (as
  `reference/objectdiff.py`, D-033); numbers of the same kind are equal within 1/1000; strings and names by bytes; booleans; arrays item by item (a missing item is
  added/removed); dictionaries key by key in sorted key order (a missing key is added/removed). A stream is compared twice: its
  decoded bytes (raw bytes if decoding failed; not for `/Type /Metadata` streams) are reported at `<path>#stream` when they differ,
  and its dictionary is then compared key by key at `<path>` like any dictionary (including `/Length` and `/Filter`). A stream on one
  side and a non-stream on the other is a changed value reported at `<path>#stream`, and the two values are still compared at `<path>`.
- `reference/objectdiff.py` implements this. Facts: f7, f8, f2→f4: 0 differences; f2→f3: `trailer/Prev` added (472) and `trailer/Size`
  changed (6 → 7); the corpus pairs in `corpus/pair-facts.json` (§11.3).

### 8.3 Myers
Classic Myers (1986) O(ND) shortest edit script, with this tie-break so results match the facts: on diagonal k at step d, take the
insertion (from k+1) when k = −d, or when k ≠ d and V[k−1] < V[k+1]; otherwise take the deletion (from k−1).
`reference/diffcheck.py` and `attribute.py` implement it.

### 8.4 Content diff (per page, by page index)
1. Operation key: the operand keys followed by the operator, separated by single spaces (e.g. `0 0 1 rg`, `<4869> Tj`, `/F1 12 Tf`).
   Numbers: round to 3 decimals, print in fixed notation without exponent, drop trailing zeros and a trailing `.`, print `-0` as `0`
   (e.g. `85.04000091` → `85.04`, `2` → `2`, `0.5` → `0.5`). Names as `/name`, strings as lowercase hex in `<…>`, arrays as `[` items `]`
   and dictionaries as `<<` keys and values `>>`, items separated by single spaces. An inline image's key follows the same rule with its
   operands from §7.1: e.g. `/W 8 /H 1 /IM true <aa> BI` (so a change of only the image data is detected).
2. Top-level blocks: `q…Q`, `BT…ET`, `BMC/BDC…EMC` (nesting counted), and every other top-level operation as its own block; an
   unbalanced block runs to the end. Block key = its operation keys joined by LF.
3. Myers on block keys. Then **moved**: for each deleted block (in order), the first unused inserted block with the same key →
   `GtPdfiMovedBlock`. Then **changed**: pair each remaining deleted block with the first remaining inserted block whose first operator
   is the same → `GtPdfiChangedBlock`, diffed by Myers on operation keys; within each run of consecutive non-same steps, pair each deleted
   operation with the first inserted operation of the same operator → `GtPdfiChangedOperation`; the rest are deleted/inserted operations.
   Remaining blocks are `GtPdfiDeletedBlock` / `GtPdfiInsertedBlock`. For counting (the pair facts of the corpus), the "deleted operations" of a
   diff are the deleted operations inside changed blocks plus all operations of deleted blocks; likewise for inserted operations;
   operations of moved blocks are counted in neither.
   Top-level blocks are found with one depth counter shared by all opener types (`q`, `BT`, `BMC`, `BDC` increment; `Q`, `ET`, `EMC`
   decrement), as `reference/diffcheck.py` does; the block tree of §5.6 is not used here.
4. Area of an operation in a document = its owner area (§7.7) in that document's rendering (`GtPdfiNoArea` if none); area of a block =
   union of its operations' areas. Each change answers its area in A and in B.
5. Pixel diff: only when both rasters exist with equal size: a pixel differs when any of R, G, B differs; compare in cells of 16×16
   pixels (cell (i, j) covers the pixels with 16i ≤ x < 16i+16 and 16j ≤ y < 16j+16); answer the cells containing at least one differing pixel.
   Otherwise `GtPdfiNoPixelDiff` with the reason.

Facts: f7 → 1 moved block, 0 differing cells at raster scale 1; f8 → 1 changed `rg`, 16 differing cells at raster scale 1 (i 0–3,
j 8–11); the corpus pairs in `corpus/pair-facts.json` (§11.3). The pixel facts need documents built with `GtPdfiMutoolBackend rasterScale: 1` from the
fixture `source.pdf`s (the fixture dumps have no rasters).

---

## 9. Findings catalog

| Class | Severity | Raised by |
|---|---|---|
| `GtPdfiXrefOffsetDriftFinding` | Error | §6.9 |
| `GtPdfiStartxrefMismatchFinding` | Error | §6.9 |
| `GtPdfiMissingHeaderFinding` | Error | §6.1 |
| `GtPdfiMissingEofFinding` | Warning | §6.8 |
| `GtPdfiNonStandardXrefRowFinding` | Warning | §6.4 |
| `GtPdfiZeroOffsetXrefEntryFinding` | Info | §6.9 (one per xref section with in-use entries at offset 0) |
| `GtPdfiNonStandardStreamEolFinding` | Warning | §6.3 |
| `GtPdfiStreamLengthFinding` | Warning | §6.3 |
| `GtPdfiMalformedObjectFinding` | Warning | §6.3 |
| `GtPdfiUnrecognizedBytesFinding` | Warning | §6.1, §6.2 (one per unrecognized segment) |
| `GtPdfiBackendRepairedFinding` | Warning | dump `repaired` true |
| `GtPdfiBackendMessageFinding` | Info | one per distinct `run.json` stderr line (first occurrence; lines split as in §4.4), except the lines about a number the dump lists as missing (§4.4) |
| `GtPdfiBackendFailedFinding` | Error | §4.2, §4.4 (failed or rejected extraction, and one per entry of `failedPages`) |
| `GtPdfiObjectMismatchFinding` | Warning | an object only in the scan, only in the backend, or a stream in one layer and not in the other |
| `GtPdfiStreamDecodeFailedFinding` | Warning | dump `decodeError`, or a Flate failure in the scan (§6.5) |
| `GtPdfiUnbalancedBlockFinding` | Warning | §5.6 blocks (phase 2; one per source, with the count; includes a `Q` with no matching `q`) |
| `GtPdfiContentSyntaxFinding` | Warning | §7.1 |
| `GtPdfiOperatorCrossCheckFinding` | Error | §7.6 |
| `GtPdfiUnresolvedResourceFinding` | Warning | §7.3 (fonts), §5.6 (a `Do` naming a missing XObject) — both phase 2 |
| `GtPdfiUnattributedEventsFinding` | Warning | §7.5 |
| `GtPdfiUnrenderedOperationsFinding` | Warning | §7.5 |
| `GtPdfiSynthesizedAppearanceFinding` | Info | §7.5 |
| `GtPdfiHiddenAnnotationFinding` | Info | raised once per hidden annotation by `GtPdfiDocument` (phase 1); §7.5 uses the same fact but raises nothing more |
| `GtPdfiUnsupportedFeatureFinding` | Info | §6.5, §6.11, §5.6 (form depth), §7.3 |

**Each finding is raised once**: for a given class and subject, only the phase that first detects it raises it; later phases reuse
that fact and raise nothing again (e.g. a missing XObject found while building form invocations in phase 2 is not raised again by
attribution in phase 3).

Every finding answers its subject (a model object the views can open) and a range where one exists. Subjects: scan findings → the
segment, xref entry or section concerned; backend findings → the document (or the page for failed pages); object findings → the
indirect object; content findings → the operation or content source; attribution findings → the source rendering; hidden/synthesized
appearance → the annotation.

---

## 10. Views

Every model object must be inspectable in detail. Rules for all views:
- list items open (spawn) the model object they show;
- every object that has a range (segments, indirect objects, values from the scan, operations, findings) has a **Source** view: the bytes
  of its range's source with that range highlighted and scrolled into view; `GtPdfiByteRange` itself has the same view. `GtPdfiFile`
  and `GtPdfiDecodedStream` show their whole content without highlight;
- views never fail on null objects: they show an empty or explanatory view instead;
- **when an object should show a view of another object, use a `forward` view** (e.g. a segment showing its range's Source, a page
  showing its page dump's events). This is the only allowed way: never duplicate the other object's view code, and never call the
  other object's view method directly (e.g. `^(range gtSourceFor: aView) priority: 20` is not allowed) — a direct call loses the
  information that one view was created from another object's view. `forward` views are filled asynchronously and cost about 1 s each
  in the view tester (D-012); that is acceptable because views are tested selectively (§11.3);
- every view declares the question it answers with `question:` (`GtPhlowView>>question:`): one short, concrete question
  about the inspected object, e.g. `question: 'Which objects does this PDF contain?'`; agents read it to know what the view is
  for. A `forward` view states the question its target view answers for this object;
- every class below has the listed views (`<gtView>` methods) by the end of the phase given; add more only if useful.

| Object | Phase 1 | Phase 2 | Phase 3 | Phase 4 |
|---|---|---|---|---|
| `GtPdfiDocument` | Memory (§7.9, forward to the estimate's Parts, with the actions Estimate (inspects the estimate) and Precise (computes the measurement in a background process and inspects it when it is ready)); Summary (name, size, version, backend, page/object/revision counts, whether the file is linearized, findings by severity); Anatomy (segments in file order: offset, length, kind, revision); Revisions; Objects (number, kind, size, range, revision, referrer count); Object tree from the trailer; Pages (raster thumbnails when rasters exist); Fonts; Images; Findings | | | |
| `GtPdfiFile`, `GtPdfiDecodedStream` | Hex (offset, hex, ASCII); Text (latin-1) | | | |
| `GtPdfiByteRange` | Source (its source's bytes with the range highlighted) | | | |
| `GtPdfiScan`, `GtPdfiRevision` | Segments; Xref; Trailer; Findings | | | |
| `GtPdfiXrefSection`, entries | Entries (number, kind, declared, target, drift) | | | |
| `GtPdfiIndirectObject` | Value tree (references open the referenced object); Source (bytes of the range, highlighted); Referrers; Location | | | |
| `GtPdfiValue` (direct values) | Value tree; Source (when the value has a range) | | | |
| `GtPdfiStream` | Raw; Decoded (text or hex); Filters; Image (only for `DCTDecode`: the raw bytes through `ImageReadWriter formFromStream:`; otherwise an explanatory text) | | | |
| `GtPdfiPage` | Summary; Memory (§7.9, forward to the measurement's Parts, with the action Measurement that inspects it); Raster (the backend raster, no overlays); Resources (with inheritance); Boxes (drawn as rectangles); Annotations; Findings | Operations; Structure (block tree, form invocations nested) | Rendered (raster with toggleable overlays per event kind; click → `GtPdfiPointQuery`); Text (glyphs with owner) | |
| `GtPdfiFont` | Summary (subtype, base font, encoding as data, embedded or not); Used by (pages) | Codespace; Widths; Text map (§7.8: one row per entry of `codeTexts`: code, text, Unicode, origin) | Glyphs used (code, unicode, count) | |
| `GtPdfiImageXObject`, `GtPdfiFormXObject`, `GtPdfiAnnotation` | Summary; Used by / appearance | Form: Operations | | |
| `GtPdfiContentSource`, blocks | | Operations (index, offset, operator, operands, family); Source text with operation highlight; Blocks | | |
| `GtPdfiOperation` | | Source (in context, highlighted); Graphics state (before/after); Explanation (one sentence from operator and operands, e.g. "re 85 808 312 25: rectangle at …") | Rendered (its units highlighted, zoomed to its area); Events | |
| `GtPdfiPageDump`, `GtPdfiSourceDump` | Summary (all fields); Events (index, kind, bbox, details); Operator names (source dumps) | | | |
| Events, `GtPdfiGlyph` | Geometry (all fields; text events list their glyphs) | | Rendered (highlight); Owner | |
| `GtPdfiRendering`, `GtPdfiAttribution` | | | Raster; Events; Matched pairs; Unattributed; Unrendered | |
| `GtPdfiPointQuery` | | | Owners, topmost first | |
| `GtPdfiDocumentDiff` | | | | Summary; Memory (§7.9, forward to the estimate's Parts, with the actions Estimate (inspects the estimate) and Precise (computes the measurement in a background process and inspects it when it is ready)); Objects (path differences); Pages; Page changes (priority 31, one row per page diff: page; operations `<A count> -> <B count>`; the non-zero counts of changed, deleted and inserted operations and moved blocks, or `no change`; the change categories `<name> <count>` joined by `, `; the first three changed text-showing operations as `<A text> -> <B text>` joined by `; `, then `; … (<count>)` when there are more; a page in only one document shows its description under operations); Noise rules |
| `GtPdfiMemoryEstimate`, `GtPdfiMemoryMeasurement` | | | | Summary (objects, size, bytes; for an estimate the pages sampled); Parts (part, source, objects, size, % of the bytes; items spawn the part); By source (objects, size, % per source); Classes (class, instances, size, %, merged over the parts); an estimate also Precise (forward to the measurement's Parts, computed when it is opened, with the action Measurement that computes the measurement in a background process and inspects it) |
| `GtPdfiMemoryPart` | | | | Classes (class, instances, size, %). Sizes are KiB below 1 MiB and MiB above, with one decimal |
| `GtPdfiPageDiff`, `GtPdfiContentDiff` | | | | Side by side (both rasters with changed areas highlighted; from phase 5 scaled to fit, with a toggle per kind of difference and actions to open each page or the full-size panes, §14.6 D-058); Side by side (operations) (the same without the pixel cells, D-039; from phase 5 one layer per change category, §14.6 D-060); Block changes; Operation changes; Pixel cells |
| `GtPdfiFinding` | Description; Subject; Source (range highlighted) | | | |

Phase 5 adds the views of §14.4 (operation types), §14.5 (typed changes) and §14.6 (categories); they follow every rule above.

Column meanings: in the document's Objects view, *kind* is the value's kind (dictionary, stream, array, …) and *size* the length of its
range (empty when it has none). The Fonts view lists every font dictionary (`/Type /Font`, CIDFonts included, shown with their Type0
parent) and the Images view every image XObject (`/Subtype /Image`) of the effective table, each with the pages that use it. In phase 1
"uses" means reachable from the page's `/Resources`, directly or through the `/Resources` of form XObjects in them (no content
stream is read); from phase 2 on it is still the same reachability rule.

Rendered and Raster views: the raster `Form` from `GtPdfiRaster`; overlays at area × `raster.scale`. Spawn objects from elements with
`anElement phlow spawnObject: anObject`. Without a raster (e.g. fixtures, scale 0), draw the geometry (paths, glyph areas) on a blank
page of the page `bounds`.

---

## 11. Examples

### 11.1 Example classes and style
- Package `GtPdfi-Examples`, classes subclass `Object`, methods on the instance side with the `<gtExample>` pragma, in protocol `examples`.
- Every example **answers the object it built** (a document, a page, an operation, a diff, a finding…), so it can later be used in
  documentation and opened in the inspector. Assert facts with `self assert:` and `self assert: actual equals: expected`; compare
  floating-point values with a tolerance of 0.001 (`self assert: (actual - expected) abs < 0.001`).
- Build examples on each other: an example that needs the f2 document calls the example that answers it.
- Name examples after what they show (e.g. `f2Document`, `f2PageOperations`, `f4XrefDriftFindings`, `f5WidgetAttribution`).
- Classes: `GtPdfiDumpReaderExamples`, `GtPdfiScanExamples`, `GtPdfiDocumentExamples`, `GtPdfiContentExamples` (phase 2),
  `GtPdfiAttributionExamples` (phase 3), `GtPdfiDiffExamples` (phase 4), `GtPdfiOperationTypeExamples` (phase 5, §14.7),
  `GtPdfiCorpusExamples`, `GtPdfiViewsExamples`. Additional instructions may add example classes in their own package.

### 11.2 Fixtures on disk
- `GtPdfiFixtures` (package `GtPdfi-Examples`) answers the spec directory: class-side `specDirectory`, answering the class variable
  `SpecDirectory` when it was set with `specDirectory:`, and otherwise the `spec` folder of the gt4pdf repository where
  Metacello clones it next to the image: `FileLocator imageDirectory asFileReference / 'pharo-local' / 'iceberg' / 'feenkcom' /
  'gt4pdf' / 'spec'`. Examples read files from there and never copy them into methods.
- A fixture document: `GtPdfiDocument bytes: (fixtures/<name>/source.pdf) binaryContents name: '<name>' backend: aBackend`, where
  `aBackend` is `GtPdfiDumpBackend source: (GtPdfiDirectoryDumpSource on: fixtures/<name>/dump)`.
- Fixture names: `GtPdfiFixtures class>>fixtureNames` answers f1–f10 (the earlier examples iterate it), `typedFixtureNames` the f11 pair,
  and `laterFixtureNames` f12–f22. These twelve were added after phase 5 for further rules: `f12-ligatures` (§7.5),
  `f13-linearized` (§6 rules 8 and 9, §5.2), `f14-links` (§5.5), `f15-render-modes` (§7.5 text runs), `f16-literal-eols` (§6 rule 3),
  `f17-direct-annotations` (§4.1, §4.3, §5.5), `f18-object-gaps` (§4.4), `f19-deleted-rows` (§6 rule 9), `f20-to-unicode` and
  `f21-simple-encodings` (§7.8), and the pair `f22-apostrophe-a`/`f22-apostrophe-b` (§7.8, §14.5). Their facts are the f12–f22
  sections of `EXPECTED-FACTS.md`.
- **Corpus**: a corpus is a `GtPdfiCorpus` (abstract, package `GtPdfi-Examples`) answering `keys` (its document keys, sorted by code
  point), `bytesOf: aKey` (the PDF bytes of a document), `factsFile` (the `FileReference` of its per-document facts file) and `facts`
  (key → the per-document facts of that file, parsed with `STONJSON`), and `pairFacts` (pair key `A -> B` → all facts of that diff
  pair, the change categories included). `GtPdfiFileCorpus` (package `GtPdfi-Examples`) is the corpus of
  `GtPdfiFixtures specDirectory / 'corpus'`: it reads the PDFs from there, its `factsFile` is `corpus-facts.json`, and its `pairFacts`
  come from `corpus/pair-facts.json`. The phase-4 and phase-5 corpus examples give `pairFacts` to the check (`corpus:phase:pairs:`,
  §11.3); phase 5 takes the pairs whose facts include `page 1 change categories`, and the check leaves that fact out before phase 5
  (`expectedPairFactsFrom:`), as it adds the document facts phase by phase. A key is the PDF's file name in `corpus/` (e.g.
  `c01-graphics.pdf`); `corpus-facts.json` is `{"backend", "note", "documents": {key → facts}}`. `pair-facts.json` is
  `{"backend", "note", "pairs": {"A -> B" → facts}}` with the keys of both documents (e.g. `p1-ragged.pdf -> p1-justified.pdf`); its
  facts are `objectDifferences` (the count, as a string), `object <path>` (`added`, `removed` or `changed <A> -> <B>`, values printed as
  GtPdfi prints them), `page 1 operations` and `page 1 top-level blocks` (`<A> -> <B>`), `page 1 moved blocks` (`<first>-<last> ->
  <first>-<last>` per moved block, 0-based operation indexes, joined by `, `; empty when none), and four count facts (`page 1 changed
  operations`, `page 1 deleted operations`, `page 1 inserted operations`, `page 1 change categories`) given as JSON objects name →
  count, which the check formats with `GtPdfiCorpusCheck class>>countsString:` before comparing. The corpus check and its examples use only these five selectors; additional instructions
  may add another corpus as a subclass in their own package.

### 11.3 What the examples cover
- `GtPdfiDumpReaderExamples`: every fixture dump reads; each of the 13 rejection cases of `check_validator_rejects.py` (applied to the f2
  dump loaded into a `GtPdfiInMemoryDumpSource`) is one example answering the `GtPdfiDumpFormatError` it raised, asserting the path given there.
- `GtPdfiScanExamples`: the byte-scan facts of f1–f10 in `EXPECTED-FACTS.md`, exactly (segments, offsets, revisions, sections, findings),
  plus exactly the three synthetic cases listed under "Synthetic scan cases" in `EXPECTED-FACTS.md` (built from f2's bytes in the
  example). The corpus covers the other scan rules (19-byte rows, `stream` + CR, wrong `/Length`, indirect `/Length`, drift, startxref
  mismatch): 19-byte rows in `c09-cr-line-endings.pdf` (2 sections) and `c10-scan-anomalies.pdf` (one section of 19-byte and one of
  21-byte rows); `stream` + CR in `c07-annotations.pdf` (2), `c09` (4) and `c10` (1); wrong `/Length` in `c09` (4, too long after the
  line-end conversion) and `c10` (too short, too long and missing: 3); indirect `/Length` in `c10` (defined before and after the stream,
  no finding); drift in `c09` (12) and `c10` (1); startxref mismatch in `c09` (3) and `c10` (1). Both are repaired by the backend.
- `GtPdfiDocumentExamples`: backend facts and joined findings of f1–f10 (e.g. f4: repaired + messages + drift; f5: annotation and
  appearance; f6: compressed objects present in both layers with ranges in the decoded object stream; f9: the scan's decode failure
  and the backend's empty stream with its two messages).
- `GtPdfiContentExamples` (phase 2): operation sequences, blocks, codespace (including the mixed-width CMap built in the example),
  the graphics-state facts of f2 and f5 in `EXPECTED-FACTS.md`, the f10 inline-image operations, cross-check.
- `GtPdfiAttributionExamples` (phase 3): owners per fixture as listed in `EXPECTED-FACTS.md`; the f2 glyph area of §7.7; a point query.
- `GtPdfiDiffExamples` (phase 4): f7, f8 (object diff, content diff, and the pixel diff with raster scale 1), f2→f3 object diff. The
  pixel-diff examples build the documents with `GtPdfiMutoolBackend rasterScale: 1`; without mutool they answer the
  `GtPdfiNoPixelDiff` and assert nothing about cells.
- f12–f14 (§11.2): `GtPdfiScanExamples` their byte-scan facts (for f13: one revision, `isLinearized`, the first-page trailer, no
  findings); `GtPdfiDumpReaderExamples` their dumps (empty stderr) and f12's ten glyphs with its two character continuations;
  `GtPdfiDocumentExamples` f13 (also without a backend layer: one page) and f14 (its two annotations, with and without a backend
  layer); `GtPdfiAttributionExamples` f12's owners; `GtPdfiViewsExamples` the views of the three documents and of a character continuation.
- f15–f19 (§11.2): `GtPdfiScanExamples` their byte-scan facts (f19: one `GtPdfiZeroOffsetXrefEntryFinding`, no drift);
  `GtPdfiDumpReaderExamples` their dumps (f17: the direct annotation source, `objectNum` 0, `annotsIndex` 1; f18: four stderr lines);
  `GtPdfiDocumentExamples` f17 (three annotations, two of them direct) and f18 (no findings); `GtPdfiAttributionExamples` the owners
  of f15, f16 and f17's Square appearance; `GtPdfiContentExamples` an operation that spans two streams (no finding) and one
  unbalanced-block finding for a source with two unbalanced closers.
- `GtPdfiMemoryExamples` (§7.9): the parts of f2 (dump backend) add up to one walk of the document without stops; the estimate of a
  document of at most 8 pages equals its measurement; a page's measurement has no Document part; the Rasters part is empty at raster
  scale 0 and holds the PNG bytes at raster scale 1 (only with mutool); the f8 diff has a Diff part and `A: `/`B: ` parts.
- f20–f22 (§11.2): `GtPdfiScanExamples` their byte-scan facts; `GtPdfiDumpReaderExamples` their dumps (f20: one stderr line).
  `GtPdfiTextExamples` (new, phase-2 style, no backend):
  - the text of every code of f20 and f21 from the fonts alone, with its origin, and the `codeTexts` of their fonts;
  - the tables of `GtPdfiTextEncodings` equal to `text-encodings.json`;
  - the f22 diff without a backend layer: its categories, and the character changes with their texts.
  `GtPdfiTextExamples` also has the agreement of §7.8 over the fixtures (dump backend) and over the corpus
  (`GtPdfiMutoolBackend rasterScale: 0`; without mutool it asserts nothing). `GtPdfiViewsExamples` covers the views of the text maps
  and code texts.
- `GtPdfiCorpusExamples`: one example per phase (`corpusPhase1` … `corpusPhase4`; `corpusPhase5` in §14.7), each answering a
  `GtPdfiCorpusCheck` of `GtPdfiFileCorpus` and asserting that it has no mismatches. `GtPdfiCorpusCheck`, `GtPdfiCorpusEntry` and
  `GtPdfiCorpusMismatch` (package `GtPdfi-Examples`) work on any `GtPdfiCorpus` (§11.2) and on nothing else. The check is created with
  `GtPdfiCorpusCheck corpus: aCorpus phase: aNumber keys: aCollection` (phases 1–3, per document) or `GtPdfiCorpusCheck corpus: aCorpus
  phase: aNumber pairs: aDictionary` (phases 4 and 5, pair key → expected facts). The check holds, per
  document key (or pair key), the expected facts, the actual facts and the mismatches; its views are Documents (key, status, mismatch
  count) and Mismatches (key, fact, expected, actual). Documents are built with `GtPdfiMutoolBackend rasterScale: 0`. If the mutool
  executable does not exist, the check answers itself in a "backend unavailable" state, asserts nothing, and says so in its view.
  Facts per phase: phase 1 — `byteSize` (equal to both the manifest value and the scanned file size), `pdfVersion` (backend layer, the
  manifest value), `pageCount`, `repaired`, `objectCount`, `scanFindings` (count per class of the five scan checks); phase 2 — no
  `GtPdfiOperatorCrossCheckFinding`; phase 3 — `eventCounts`, `glyphCount`, `unattributedUnits` for every source; phase 4 — the pair
  facts of the corpus (`pairFacts`, keys `A -> B`): object diff and content diff of page 1 (e.g. pair key
  `p1-ragged.pdf -> p1-justified.pdf`). Extracting all 22 corpus documents takes about 4 s outside the image. If a corpus example takes longer than 40 s in the
  image, split it into examples `corpusPhase<N>Part1`, `corpusPhase<N>Part2`, …, each covering about 15 consecutive keys in sorted
  order, so that no single MCP call runs longer.
- `GtPdfiViewsExamples` — **selective, not exhaustive** (decided by the user, answering D-014). Every view must still be created as §10
  says, and **every `<gtView>` method must be exercised**, but not on every object of every fixture. `assertObjectPhlowViewsFor:` costs
  a noticeable time per object (most of it in GT's own Meta view, more during a full GC), so choose few objects:
  1. **Document views for every fixture**: the `GtPdfiDocument` of each fixture (f1–f10, both documents of the f7 and f8 pairs; from
     phase 5 on also both documents of the f11 pair) passes `assertObjectPhlowViewsFor:`. These are the main views and must be checked on
     every fixture.
  2. **One representative per class**: for every other GtPdfi class that defines a `<gtView>` method, at least one instance with real
     content passes `assertObjectPhlowViewsFor:` — pick the fixture where the class is most interesting (e.g. a compressed xref entry
     from f6, a widget annotation from f5, an undecoded stream from f9, an inline-image operation from f10). Add a second instance only
     where a view behaves differently (e.g. a page with and without raster, a stream with text and with binary content).
  3. **Null objects**: for each class whose views can meet a null object (no backend, no raster, no range, no appearance), one instance
     in that state, e.g. a document built with `GtPdfiNoBackend`.
  4. **Coverage guard**: one example, `viewClassesCovered`, collects the GtPdfi classes that define `<gtView>` methods (in the packages
     `GtPdfi-Model`, `GtPdfi-Mutool` and `GtPdfi-Examples`) and asserts that each of them is represented by at least one object checked in 2.; it answers the list of classes with
     the object used for each.

  Group the checked objects into examples that each run well under 40 s (about 12 objects per example); each example answers the
  objects it checked. Later phases add representatives for their new classes (phase 2 content sources, operations and blocks; phase 3
  renderings, glyphs, attributions, a point query; phase 4 the diffs). The representatives of `GtPdfiCorpusCheck` and
  `GtPdfiCorpusEntry` come from `GtPdfiFileCorpus`, and the `GtPdfiMissingPageDiff` representative from the corpus pair in which a page
  exists on one side only (no fixture has two pages): the check representative is a phase-1 check of `c01-graphics.pdf`, and the pair
  is `p3-update-once.pdf -> p3-update-twice.pdf` (page 3 exists only in B). The phase-1 split into 51 parts (D-012, D-014) is replaced by
  this rule: restructure those examples accordingly.
- **Crash fallback**: the runner's `document` + `page:<n>` fallback and `failedPages` are exercised with a test double,
  `GtPdfiCrashingMutoolBackend` (package `GtPdfi-Examples`, a `GtPdfiMutoolBackend` whose script throws a JavaScript error for every
  invocation except `document`), because no fixture or corpus PDF crashes the extractor any more (D-011).

---

## 12. Phases

### 12.1 Phase 1 — bytes, objects, structure
§5.1–5.5, §4 complete (reader, extractor, runner), §6 complete, the findings of §9 raised by these, the phase-1 views of §10, the
phase-1 examples of §11.

### 12.2 Phase 2 — content
§5.6, §7.1–7.4, §7.6, their findings, phase-2 views and examples.

### 12.3 Phase 3 — rendering and attribution
§5.7, §7.5, §7.7, their findings, phase-3 views (including Rendered views and point queries) and examples.

### 12.4 Phase 4 — diff
§5.8, §8, phase-4 views and examples.

### 12.5 Phase report (when you stop)
(This section applies to every phase, including phases 5–7 below.)
List: classes created (public and private helpers), the result of `examplesInClassesRun` on all `GtPdfi*Examples` classes (passed/failed,
failing examples with reasons), any deviation from this document and why, and open questions. Then list the decision-log entries
added in this phase (number and title), and separately those with a suggested change to the instructions. Update `PROGRESS.md` with
the phase-report milestone before you send the report. Do not start the next phase: the orchestrator does (§0.7). The report goes in
your final message, which is what the orchestrator receives.

### 12.6 Phase 5 — operation types and typed changes
§5.10 and §14 complete, on top of the phase-4 implementation; the phase-5 examples of §14.7; every example of phases 1–4 still passes.

### 12.7 Phase 6 — documentation database
§15 complete, on top of the phase-5 implementation; the checks of §15.7 pass; every example of phases 1–5 still passes. The phase
report also gives the registration expression of §15.6 and lists the pages of the database.

### 12.8 Phase 7 — text from fonts and memory
§7.8 and §7.9 complete, on top of the phase-6 implementation: the text maps and the font text of shown characters, the agreement
with MuPDF, the memory walk with its measurement and estimate, the views of §10 that name §7.8 or §7.9, and their examples (§11.3:
`GtPdfiTextExamples`, `GtPdfiMemoryExamples`, and their views in `GtPdfiViewsExamples`); every example of phases 1–6 still passes,
and so do the checks of §15.7.

---

## 13. Out of scope

Editing or writing PDFs; encryption/decryption; filters other than FlateDecode in Smalltalk (the backend decodes everything);
Type3 glyph procedures as separate content sources; transparency group semantics beyond listing the markers; text extraction
quality; making a PDF generator traceable (a later step); a polished UI beyond the views listed.
Phase 5 in particular does not: move the operators' behaviour (`interpret:with:`, `addExpectedUnitsOf:to:`, `shownStringsOf:`,
`explanationOf:`, the block role, the cross-check names) from the operators to the operation types; change how changed operations are
paired (§8.4.3 stays by operator name, so a `Tj` in A and a `TJ` in B stay a deleted and an inserted operation); give deleted, inserted
or same operations a class per type; decode text without a backend (no `/ToUnicode` or encoding tables in Smalltalk); render inline
images or shadings in a view.

---

## 14. Operation types and typed changes (phase 5)

**Why.** Every operation is a `GtPdfiOperation` today, so a `Tj` and a `cm` show the same views, and every changed operation shows the
same Summary. When one character of a line changes width, every following word of the line moves a fraction of a point: the content
diff reports the text-showing operation with the different character and every text-positioning operation that only places a
following word a little further, all as changed operations. The user cannot see which ones changed text and which ones only moved, nor
which words moved. Phase 5 gives each kind of operation a class with views that show what the operation means, gives changed
operations a class with views that show what changed, and groups the changes of a diff into categories (f11: "text changed 1, text
moved 1", among others).

**Starting point.** Phases 1–4 are implemented. Read `PROGRESS.md` and `DECISIONS.md` first — in particular D-039 (the view Side by side
(operations) on `GtPdfiContentDiff`) and D-040 (the view Side by side on `GtPdfiChangedOperation`, and `GtPdfiOperation>>highlightElement`
and `page`), which the user added after phase 4. Keep everything that works; phase 5 changes existing behaviour only where this section
says so.

**New fixture pair.** `fixtures/f11-typed-a` and `fixtures/f11-typed-b` (source PDFs and dumps, built by `make_fixtures.py
typed_operations`) are new in phase 5; their facts are the f11 sections of `EXPECTED-FACTS.md`, and `reference/optypes.py` reproduces
the phase-5 ones. Earlier examples do not use f11 and must not change.

### 14.1 Rules
1. **The operator chooses the class of the operation.** Every operator answers the class of the operations it heads with
   `operationClass`. Define `operationClass` on the family classes of §7.2 (`GtPdfiTextShowingOperator`, `GtPdfiColorOperator`, …) and
   override it on the effect subclasses where §14.2 puts operators of one family into different types: under the special graphics state
   family `GtPdfiSaveOperator` and `GtPdfiRestoreOperator` (→ block delimiter) versus `GtPdfiConcatenateMatrixOperator` (→ transform);
   under the text state family `GtPdfiFontOperator` (→ font); under the general graphics state family `GtPdfiExtGStateOperator` (→ ExtGState).
   `GtPdfiUnknownOperator` answers `GtPdfiOperation`. `GtPdfiContentTokenizer>>addOperationOf:from:` — the only place that creates
   operations — sends `anOperator operationClass` and instantiates that class with the existing factory
   (`index:operator:operands:range:source:`). No class checks, no name checks, no table from token to class.
2. **The type depends only on the operator**, never on operands or resources: a `Do` is a `GtPdfiXObjectOperation` whether it names an
   image, a form or a missing XObject (its views ask the XObject, §14.4); an operation with malformed operands keeps its type and its
   views show what they can (they never fail, §10).
3. **`GtPdfiOperation` stays** the superclass of every type and the class of the generic operations (`d0`, `d1`, unknown operators). Its
   state, factory, behaviour and views stay. Changed: its Summary gains two rows and its Rendered view highlights the effect operations
   (§14.4).
4. **The operators keep their behaviour** (interpretation, expected units, shown strings, explanations, block roles, cross-check names).
   The operation types add views and the phase-5 queries of §14.3–§14.6 only (§13). The operators may answer data those queries need
   (e.g. the field a `Tc` sets: `fieldsSet` on the effect subclasses), so a type shared by several operators asks its operator instead
   of checking its name (D-043).
5. **Pairing is unchanged** (§8.4.3, by operator name). Both operations of a changed pair therefore have the same operator and the same
   class, and the class of the change is chosen by the A operation alone (§14.5). No fact of phases 1–4 changes.
6. **Views**: the type-specific views come first (priorities 1–9); the existing views keep their priorities (Source 10, Explanation 15,
   Graphics state 20, Operands 25, Summary 30, Rendered 40, Events 45 on operations; Summary 10 and Side by side 15 on changed
   operations). The forward rule of §10 applies to every view here: when a view shows a view of another object it is a `forward` view.
   When the forwarded object can be a null object, that null object must answer the same view selector with an explanatory view
   (§14.4 lists them).
7. **Fixed selectors.** Examples and forward views depend on these names, so use exactly them: `operationClass` (operators);
   `effectOperations`, `effectArea`, `shownCharacters`, `text` (text-showing operations), `changeTo:`, `categoryName` (§14.3–§14.6 on
   operations and operation changes); `effectAreaInA`, `effectAreaInB` (operation changes); `changeCategories` (`GtPdfiContentDiff`);
   the view methods `gtPathFor:` (Path of a path painting operation, the target of the Clip view) and `gtChangeCategoriesFor:` (Change
   categories, the target of the page diff's forward view). Every other selector, including the other view methods, is yours to choose (§0.2).

### 14.2 Operation types
The three classes marked abstract are only superclasses; never instantiate them. Every other class of the table is concrete, also when
it has a subclass: `GtPdfiTextStateOperation` is the class of the `Tc Tw Tz TL Tr Ts` operations and the superclass of
`GtPdfiFontOperation`; likewise `GtPdfiGraphicsStateOperation` (`w J j M d ri i`) and `GtPdfiExtGStateOperation` (`gs`), and
`GtPdfiBlockDelimiterOperation` (`q Q BT ET BX EX`) and `GtPdfiMarkedContentOperation` (`MP DP BMC BDC EMC`). A subclass inherits the
views of its superclass and adds its own.

| Class | Superclass | Operators | Category noun (§14.6) |
|---|---|---|---|
| `GtPdfiDrawingOperation` (abstract) | `GtPdfiOperation` | — (operations that produce rendered units themselves) | — |
| `GtPdfiTextShowingOperation` | `GtPdfiDrawingOperation` | `Tj TJ ' "` | text |
| `GtPdfiPathPaintingOperation` | `GtPdfiDrawingOperation` | `S s f F f* B B* b b* n` | painting |
| `GtPdfiXObjectOperation` | `GtPdfiDrawingOperation` | `Do` | placed object |
| `GtPdfiInlineImageOperation` | `GtPdfiDrawingOperation` | `BI` | inline image |
| `GtPdfiShadingOperation` | `GtPdfiDrawingOperation` | `sh` | shading |
| `GtPdfiStateOperation` (abstract) | `GtPdfiOperation` | — (operations that set graphics-state fields) | — |
| `GtPdfiTextPositioningOperation` | `GtPdfiStateOperation` | `Td TD Tm T*` | text position |
| `GtPdfiTextStateOperation` | `GtPdfiStateOperation` | `Tc Tw Tz TL Tr Ts` | text style |
| `GtPdfiFontOperation` | `GtPdfiTextStateOperation` | `Tf` | text style |
| `GtPdfiGraphicsStateOperation` | `GtPdfiStateOperation` | `w J j M d ri i` | graphics state |
| `GtPdfiExtGStateOperation` | `GtPdfiGraphicsStateOperation` | `gs` | graphics state |
| `GtPdfiColorOperation` | `GtPdfiStateOperation` | `CS cs SC SCN sc scn G g RG rg K k` | colour |
| `GtPdfiTransformOperation` | `GtPdfiStateOperation` | `cm` | transform |
| `GtPdfiPathBuildingOperation` (abstract) | `GtPdfiOperation` | — (operations that build the path a later painting operation paints) | — |
| `GtPdfiPathConstructionOperation` | `GtPdfiPathBuildingOperation` | `m l c v y h re` | geometry |
| `GtPdfiClippingOperation` | `GtPdfiPathBuildingOperation` | `W W*` | clip |
| `GtPdfiBlockDelimiterOperation` | `GtPdfiOperation` | `q Q BT ET BX EX` | structure |
| `GtPdfiMarkedContentOperation` | `GtPdfiBlockDelimiterOperation` | `MP DP BMC BDC EMC` | marked content |
| `GtPdfiOperation` | — | `d0 d1` and every unknown operator | other |

Settled cases: `'` and `"` are text showing (they also move to the next line and `"` also sets the spacing — the Graphics state view
shows that). `n` is path painting (it paints nothing but ends the path and applies a pending clip). `MP` and `DP` mark a point and open no
block; they are marked-content operations whose Block view explains that (§14.4). Where a view shows the type of an operation (the
Summary row `Type`), it shows the category noun of this table (`text`, `text position`, …; `other` for the generic class).

### 14.3 Effect operations and effect areas
Many operations draw nothing themselves (a `Tm`, an `rg`, a `cm`, an `re`): their effect is visible only in the operations drawn after
them. Every operation answers its **effect operations** (`effectOperations`), in content order, all in the same content source (forms
invoked by a `Do` are not followed). Its **effect units** are the rendered units of its effect operations, and its **effect area** the
union of their areas (end of this section). The effect operations are:
- **drawing operations** (`GtPdfiDrawingOperation` subclasses) → the operation itself;
- **path building operations** (`m l c v y h re W W*`) → the first path painting operation (`S s f F f* B B* b b* n`) after it in the
  source, or none;
- **state operations** (`GtPdfiStateOperation` subclasses) → the drawing operations "drawn with this state": let S be this operation's
  own state after (`stateAfter`, §7.4 — defined for every operation, also the first of a source). Walk the operations after it in order;
  **stop** at the first operation whose state after differs from S in any field this operation sets (that operation is not included,
  even if it draws); include every drawing operation passed on the way that **uses** at least one of those fields. A drawing operation that
  uses none of them does not stop the walk; it is simply not included. The walk also ends at the end of the source;
- **block delimiters, marked content and generic operations** → none.

Fields an operation sets (names of the `GtPdfiGraphicsState` fields). Compare a field of two states with `=` on the values its accessor
answers: numbers by value, `GtPdfiMatrix` (CTM, line matrix) by its six numbers (its existing `=`), colours as arrays of components
element by element, the dash as its array (element by element) and its phase (both must be equal), names as strings, the font as the
same object:

| Operators | Fields set |
|---|---|
| `Td TD Tm T*` | line matrix (`TD` also sets the leading, which is not counted here) |
| `Tc`, `Tw`, `Tz`, `TL`, `Tr`, `Ts` | character spacing, word spacing, horizontal scaling, leading, render mode, rise (one each) |
| `Tf` | font and font size |
| `w`, `J`, `j`, `M`, `d`, `ri`, `i` | line width, line cap, line join, miter limit, dash (array and phase), rendering intent, flatness (one each) |
| `gs` | the fields set by the entries its ExtGState dictionary (`source extGStateNamed:`) has, among `/LW` (line width), `/LC`, `/LJ`, `/ML`, `/D` (dash), `/Font` (font and size) — the entries §7.4 applies; a missing ExtGState (the empty dictionary) sets no fields, so the `gs` has no effect operations |
| `CS SC SCN G RG K` | stroke colour space and stroke colour |
| `cs sc scn g rg k` | fill colour space and fill colour |
| `cm` | CTM |

Fields a drawing operation uses:

| Operators | Fields used |
|---|---|
| `Tj TJ ' "` | CTM, line matrix, font, font size, character spacing, word spacing, horizontal scaling, leading, rise, render mode, rendering intent, fill colour space and colour, stroke colour space and colour |
| `f F f*` | CTM, rendering intent, flatness, fill colour space and colour |
| `S s` | CTM, rendering intent, flatness, stroke colour space and colour, line width, line cap, line join, miter limit, dash |
| `B B* b b*` | the union of the two rows above |
| `n` | CTM, rendering intent, flatness |
| `Do`, `BI`, `sh` | CTM, rendering intent |

Consequences worth knowing (all in `fixtures/EXPECTED-FACTS.md`, f11): a `Td` is followed by its `Tj` and stops at the next `Td`, `Tm`,
`T*`, `'`, `"` or `BT` (they change the line matrix); `0 Tc` stays in effect after `ET` and `Q` when they do not change the character
spacing, so it reaches the text of later text objects; a fill colour is not used by `S`, `Do`, `n` or `sh`; a `gs` whose ExtGState sets
the same value as before still has effect operations. `reference/optypes.py <dump>` prints the effect operations of a page.

The **effect area** of an operation (`effectArea`) is the union of the areas (§8.4.4) of its effect operations in its document's
rendering, or `GtPdfiNoArea`. The **effect units** are the rendered units of its effect operations. An operation change answers
`effectAreaInA` (the effect area of its A operation, in A's rendering) and `effectAreaInB` (of its B operation, in B's rendering); the
side without an operation (`GtPdfiNoOperation` of a deleted or inserted change) answers `GtPdfiNoArea`. The own area of §8.4.4 (`area`,
`areaInA`, `areaInB`) does not change: f8's changed `rg` still has an empty own area.

### 14.4 Views of the operation types
Data used by several views:
- **Shown characters** (`shownCharacters`; each a `GtPdfiShownCharacter`: index from 1, code, font, glyph or `GtPdfiNoGlyph`, text) of a
  text-showing operation: split each shown string with the codespace of the font in the operation's state before (§7.3), exactly as the
  attribution walk does (`GtPdfiExpectedUnitWalk>>addGlyphsOf:`: `state font codespace codesOf: string bytes`). A code is the
  `ByteArray` of its bytes, as the split answers it; views show it as lowercase hex in angle brackets (`<65>`, `<0f5b>`), like
  `GtPdfiExpectedGlyphUnit>>codeHex`. The attribution walk creates one expected glyph unit per code, in the same order, owned by the
  operation; the glyph of the k-th code is the glyph of the actual unit matched to that k-th unit (the matched ones are among the
  rendering's `matchesOwnedBy:` the operation), or `GtPdfiNoGlyph` when that unit is unrendered or the page has no rendering
  (`GtPdfiNoRendering`). The **text** of a shown character is the text its font gives the code (§7.8; before phase 7 no code has one); for a code without one, the
  character of its glyph (`unicode`); otherwise U+FFFD. Its **text origin** names where the text came from: the origin of the
  `GtPdfiCodeText`, `glyph`, or `none`. The **text** (`text`) of a text-showing operation is the texts of its shown characters in
  order.
- **Line origin** of a text-positioning operation: the point (0, 0) transformed by its line matrix after (text space → user space of the
  content stream), then by its CTM after (→ default user space), then by the `userToDevice` of the page dump of the page its source
  renders on (→ device space, §4.1; the page of `source rendering`). Without a page dump (no backend, `GtPdfiNoRendering`) the view
  shows the point in default user space (after the line matrix and the CTM only), labelled "user space".
- **Swatch** of a colour: `DeviceGray` [g] → RGB (g, g, g); `DeviceRGB` as it is; `DeviceCMYK` [c m y k] → RGB with r = (1−c)(1−k), g = (1−m)(1−k),
  b = (1−y)(1−k); components clamped to 0..1. Any other colour space has no swatch: show the space name and the components.
- **Transform** of a `cm` with operands a b c d e f: translation (e, f), scale x √(a²+b²), scale y √(c²+d²), rotation atan2(b, a) in
  degrees.
- **Operand meanings** (D-056): every operator answers `operandMeanings`, one short text per operand in the order of its operand names
  (default: none), and `meaningOfOperandAt:` (empty when there is none). They are overridden on the per-operator effect classes whose
  operand names need explaining: `Tm` and `cm` (a, d: scale, 1 = none — for `cm` also "for an image: its width / height in pt"; b, c:
  rotation or skew, 0 = none; e, f: the translation — for `Tm` the line start and the baseline in user space, f upwards), `Td`, `TD`,
  `Tf`, `Tc`, `Tw`, `Tz`, `TL`, `Tr` (the mode values), `Ts`, `w`, `J` and `j` (the values), `M`, `d`, `ri`, `i`, `gs`, and the device
  colours ("level of red, from 0 to 1", from the operand names). Operators that share a class (text showing, path construction) have no
  meanings: their names say enough, and choosing a text by the operator name is not allowed (§1). The PDF operand names themselves stay.
- **The painting operation** of a path building operation: the one element of its effect operations (§14.3: the first path painting
  operation after it), or `GtPdfiNoOperation` when it has none.
- **The path** of a path painting operation: the path building operations (`m l c v y h re W W*`) that come after the previous path
  painting operation of the source (or after the start of the source) and before it — both ends excluded; other operations in between
  (e.g. a colour) are not part of the path. Take them from `source operations` by index.
- **The block** of a block delimiter: the block among `source blocks` (all blocks of the source's block tree, §5.6) whose `opener` or
  `closer` is this operation (identity), else `GtPdfiNoBlock` (an `MP`/`DP`, or a closer that closes no block).
- **The form invocation** of a `Do`: the invocation among `source formInvocations` whose `operation` is this operation (identity), else
  `GtPdfiNoFormInvocation` (an image or missing XObject, or a form `Do` that §5.6 did not expand).
- Resources (all through the operation's content source, so a form's operation uses the form's resources, §7.1): the XObject is
  `source xObjectNamed:` (a `GtPdfiImageXObject`, `GtPdfiFormXObject` or `GtPdfiMissingXObject`); the ExtGState dictionary
  `source extGStateNamed:` (a `GtPdfiDictionary`, empty when missing); the shading is the value of the entry with the operand's name in
  `source resources shadings` (a `GtPdfiDictionary` of the `/Shading` category), resolved; the properties of `DP`/`BDC` are their
  second operand when it is a dictionary, else the resolved value of the entry it names in `source resources properties`; the font of
  `Tf` is the font in its state after (a `GtPdfiFont` or `GtPdfiMissingFont`). A missing value is the absent `GtPdfiNull` of §5.3.

| Class | View (priority) | What it shows |
|---|---|---|
| `GtPdfiOperation` (all) | Summary (30, existing) | adds the rows `Type` (category noun of §14.2) and `Effect operations` (their count) |
| | Rendered (40, existing) | highlights the **effect units** (for drawing operations the same as today); without effect units the whole page, as today. `GtPdfiOperation>>highlightElement` (D-040) answers this picture, so the Side by side of §14.5 shows the same |
| | Operands (25, existing) | gains a last column Meaning: the operand meaning above when the operation has as many operands as the operator names, else empty (D-056) |
| `GtPdfiTextShowingOperation` | Text (1) | the text as one line, then the font resource name and size (state before) and the number of codes. A code without text (§14.4) shows U+FFFD in the text. When none of its codes has a text and there is no rendering (`GtPdfiNoRendering`): instead of the text, "characters unknown without a backend" and the codes in hex |
| | Characters (2) | one row per shown character: index, code (hex), text, Unicode (`U+0065`, 4 or more uppercase hex digits, one per character of the text), text origin, glyph id, advance (the glyph's `advance` in em as the dump gives it, §4.1), origin x and y (the glyph's `origin`, device space); a character without glyph shows no glyph id, advance and origin; items spawn the `GtPdfiShownCharacter` |
| `GtPdfiShownCharacter` | Summary (10) | index, code, text, Unicode, text origin, font, glyph |
| | Glyph (20) | `forward` to the glyph's Geometry (`gtGeometryFor:`); `GtPdfiNoGlyph` answers an explanatory Geometry view |
| `GtPdfiStateOperation` (all subclasses) | Effect (1; 3 for text positioning) | one row per field it sets (§14.3): field, before, after (after in bold when it differs) |
| | Drawn with (2) | the effect operations: index, operator, key (truncated), and the text for text-showing ones; items spawn the operation |
| `GtPdfiTextPositioningOperation` | Position (1) | line matrix before and after, line origin before and after, the move (after − before), the positioned text (the texts of its effect operations joined with one space) |
| `GtPdfiFontOperation` | Font (3) | `forward` to the font's Summary (`gtSummaryFor:`); `GtPdfiMissingFont` answers an explanatory Summary |
| `GtPdfiExtGStateOperation` | ExtGState (3) | `forward` to the ExtGState dictionary's Value tree (`gtValueTreeFor:`) |
| `GtPdfiColorOperation` | Colour (3) | for the side it sets (stroke for `CS SC SCN G RG K`, fill for `cs sc scn g rg k`, §14.3): colour space, components and swatch, before and after |
| `GtPdfiTransformOperation` | Transform (3) | its matrix, translation, scales and rotation; the CTM before and after |
| `GtPdfiPathBuildingOperation` (both subclasses) | Painted by (2) | `forward` to its painting operation's Rendered view (`gtRenderedFor:`); `GtPdfiNoOperation` answers an explanatory Rendered view |
| `GtPdfiPathConstructionOperation` | Geometry (1) | the points it adds in user space (from its operands; `re`: its four corners; `h`: "closes the current subpath") and in device space (as the line origin above) |
| `GtPdfiClippingOperation` | Clip (1) | `forward` to its painting operation's Path view (`gtPathFor:`); `GtPdfiNoOperation` answers an explanatory Path view |
| `GtPdfiPathPaintingOperation` | Path (1) | its path: index, operator, key of each path building operation; items spawn the operation |
| | Painting (2) | fills, strokes, even-odd, closes (the operator's parameters), applies a clip (a `W`/`W*` is in its path), and from its state before the fill colour, stroke colour and line width |
| `GtPdfiXObjectOperation` | XObject (1) | `forward` to the XObject's Summary (`gtSummaryFor:`); `GtPdfiMissingXObject` answers an explanatory Summary |
| | Form operations (2) | `forward` to its form invocation's Operations (`gtOperationsFor:`); `GtPdfiNoFormInvocation` answers an explanatory Operations view (image XObject, missing XObject, or not expanded) |
| `GtPdfiInlineImageOperation` | Image dictionary (1) | one row per dictionary entry (key, value), then a row `data` with the byte count |
| `GtPdfiShadingOperation` | Shading (1) | `forward` to the shading's Value tree (`gtValueTreeFor:`) |
| `GtPdfiBlockDelimiterOperation` (incl. marked content) | Block (1) | `forward` to its block's Operations (`gtOperationsFor:`); `GtPdfiNoBlock` answers an explanatory Operations view ("`MP`/`DP` open no block", or "unbalanced: no matching opener") |
| `GtPdfiMarkedContentOperation` | Properties (2) | `forward` to the properties' Value tree (`gtValueTreeFor:`; `GtPdfiNull` for `MP`, `BMC`, `EMC`); its Summary also shows the tag |

Null objects that a forward view of this section can reach, and the view each must answer (explanatory, never failing): `GtPdfiMissingFont`
and `GtPdfiMissingXObject` — `gtSummaryFor:` (they have only a Description view today); `GtPdfiNoOperation` — `gtRenderedFor:` and
`gtPathFor:`; `GtPdfiNoGlyph` — `gtGeometryFor:`; `GtPdfiNoBlock` and `GtPdfiNoFormInvocation` (new) — `gtOperationsFor:`. `GtPdfiNull`
already has `gtValueTreeFor:` (from `GtPdfiValue`).

### 14.5 Typed changes
**Creation.** In `GtPdfiChangedBlock>>changesOfRun:and:` replace `GtPdfiChangedOperation from: each to: other` by `each changeTo: other`:
the A operation answers a new change of the class its type names (`<class> from: self to: anOperation`, the existing factory), per this
table:

| Operation type | Changed-operation class |
|---|---|
| `GtPdfiTextShowingOperation` | `GtPdfiChangedTextShowingOperation` |
| `GtPdfiTextPositioningOperation` | `GtPdfiChangedTextPositioningOperation` |
| `GtPdfiColorOperation` | `GtPdfiChangedColorOperation` |
| `GtPdfiFontOperation` | `GtPdfiChangedFontOperation` |
| every other type | `GtPdfiChangedOperation` (as today) |

The four new classes are subclasses of `GtPdfiChangedOperation`. An operation without operands (`q`, `B`, `ET`, `W`, `n`, …) is never
changed: equal operators give equal keys. Deleted, inserted and same operations keep their classes (§13).

| Class | View (priority) | What it shows |
|---|---|---|
| `GtPdfiChangedOperation` (all changed) | Summary (10, existing) | adds the rows `Category` (§14.6), `Effect area in A`, `Effect area in B` |
| | Side by side (15, D-040, D-053) | page A next to page B (titles as in the content diff's Side by side), each pane with the **effect units** of its operation outlined in orange (A pane: A's, B pane: B's). **Both panes zoom to the same window**, the union of `effectAreaInA` and `effectAreaInB` (with the zoom of the Rendered view: a margin around it, its larger side about 400 pixels), so both show the same page region at the same scale and a change of size or position stays visible — zooming each pane to its own units would enlarge the smaller side and make unchanged surroundings look moved. When both effect areas are empty, both panes show the whole page |
| | Operand differences (20) | one row per operand position (1 to the larger operand count): name (the operator's operand name when both operations have as many operands as the operator names, else the position, from 1), A key, B key (operand keys of §8.4.1), Δ (B − A when both are numbers, empty otherwise), Meaning (D-056: the operator's meaning of that operand when the operands are named, else empty); differing rows in bold; a missing operand shows `none` |
| `GtPdfiChangedTextShowingOperation` | Text difference (5) | the A text and the B text, each on one line with its changed characters highlighted, then one row per character change (`GtPdfiCharacterChange`): kind (`replaced`, `deleted`, `inserted`), position in A, position in B, A code, text and Unicode, B code, text and Unicode |
| | Changed glyphs (6, D-054) | the visual comparison of the character changes: the two panes and the same window as Side by side (one scale), but outlining only the glyphs of the changed characters — in A the glyphs of the replaced and deleted characters, in B those of the replaced and inserted ones (a missing side outlines nothing). Share the pane-building code with Side by side; f11: only the `e` of `Hello` and the `a` of `Hallo` are outlined |
| `GtPdfiChangedTextPositioningOperation` | Movement (5) | the line origins after the operation in A and B, Δx and Δy (B − A, device space when both pages have page dumps), the positioned text in A and B, and whether the two positioned texts are the same (equal operation keys of the effect operations) |
| | Move map (6, D-055) | the move drawn: an overview with zoom and pan, a true-scale close-up and a legend — see **Move map** below |
| `GtPdfiChangedColorOperation` | Colour difference (5) | the side (fill or stroke), and for A and B the colour space, components and swatch after the operation |
| `GtPdfiChangedFontOperation` | Font difference (5) | one row for A and one for B: resource name, base font, subtype, object number, size; items spawn the font |
| `GtPdfiDeletedOperation`, `GtPdfiInsertedOperation` | Summary (10, existing) | adds the row `Category` |
| | Rendered (15) | `forward` to the Rendered view of the operation that exists |

**Move map** (D-055). Text moves are often far below a pixel (a few hundredths to a few tenths of a point), so neither Movement nor
Side by side shows them. The Move map draws them. Its content, from top to bottom, with no text above the pictures:
1. **Overview**, at first 700 pixels wide: the region around the moved text — the bounding box of both line origins (after the
   operation) and of both effect areas, plus 10 pt on every side, at least 60 pt wide (so a short word keeps its neighbours and gets
   about 11.7 px per pt), centred on that box. Layers, bottom to top: A's page and B's page at half opacity (their
   rasters; nothing when there is no raster — the drawn-geometry fallback of §10 would hide the boxes); a grid in pt with labels (step:
   the smallest number 1, 2 or 5 × 10ⁿ that is at least one eighth of the window width); the effect units of A outlined in blue and those
   of B in orange; a cross at each line origin in the same colours; a red arrow from A's line origin to B's. When the move would be
   shorter than 8 pixels, the arrow is drawn longer by a round factor (the smallest 1, 2 or 5 × 10ⁿ making it at least 40 pixels);
   otherwise it is drawn to scale. No arrow when the move is zero.
2. **Close-up** at true scale, 500 × 250 pixels around the midpoint of the two line origins, showing four times the length of the move
   but at least 1 pt in width; the same grid, boxes and crosses, and the arrow to scale; no page backdrop.
3. **Legend**: a box and a cross sample in each colour with "A: the glyphs this operation positions, and its line origin (x, y)" and
   the same for B; an arrow sample with the move and how the arrow is drawn in each picture ("drawn 50 times longer than the move" or
   "to scale"); both scales ("1 pt = … px") and whether B's page lies at half opacity over A's or there is no raster; the interactions;
   that positions are in pt in device space (user space without a page dump, §14.4).

Each picture shows, over its bottom right corner, a **pointer readout**: the page point under the mouse pointer and its offset from A's
line origin, in pt. Interactions on the overview: **zoom out** (× 2/3), **zoom in** (× 3/2) and **back to the start** are view actions
(`actionButtonIcon:tooltip:action:`, icons `zoomout`, `zoomin`, `zoomtofit`); zooming keeps the overview's centre and pixel size and
changes how much of the page it shows. **Dragging** the overview pans it: the drawing follows the mouse, and when the drag ends the
window moves by the dragged distance and everything is redrawn (grid, labels, arrow factor, legend). A **double-click** centres the
overview on that point. The view method holds no state: its stencil answers the view content element, which keeps the starting and the
current overview and redraws itself; each action reaches it with `[:aButton :aTab | aTab viewContentElement zoomBy: 3 / 2]` (the GT idiom
of `PP2Node>>gtGraphFor:`). Rebuilding the view (a new stencil value) gives a new element; every element and every picture creates its
own children, so nothing is added to two parents.

**Character changes** (Text difference): run Myers (§8.3, same tie-break) on the codes of the A and B shown characters (keys: the code in
hex). Take each **maximal** run of consecutive non-same steps (deletions and insertions with no same step between them), as
`GtPdfiChangedBlock>>changesOfRun:and:` does for operations. Within a run, pair the k-th deleted character with the k-th inserted
character (k from 1) as `replaced`; the deleted characters left over are `deleted`, the inserted ones left over `inserted`. Positions are
the characters' indexes (from 1) in A and in B; a deleted change has no B position and an inserted one no A position. The changes are
listed run by run in diff order; within a run, the replaced ones first (in order), then the deleted, then the inserted. f11: codes
`<48> <65> <6c> <6c> <6f>` → `<48> <61> <6c> <6c> <6f>` give one run (delete `<65>`, insert `<61>`), so exactly one `replaced` change at
position 2 in A and B (`e` → `a`).

### 14.6 Change categories
Every differing operation change answers its **category name** (`categoryName`). The differing operation changes of a content diff are
the existing `GtPdfiContentDiff>>differingOperations`: the changed, deleted and inserted operation changes of all its block changes —
including the deleted operations of deleted blocks and the inserted operations of inserted blocks, and none of moved or same blocks (the
counting rule of §8.4.3). The name comes from the category noun of its operation's type
(§14.2; for a deleted change the type of its A operation, for an inserted change the type of its B operation):
- changed: `<noun> changed` (e.g. `colour changed`), with one exception: a changed text-positioning operation is `text moved` (not
  `text position changed`);
- deleted: `<noun> deleted`; inserted: `<noun> inserted` (e.g. `text position deleted`, `text inserted`).

f11 has 15 categories, among them `text changed 1` and `text moved 1` (`fixtures/EXPECTED-FACTS.md`). Same operations have no category.

`GtPdfiChangeCategory` (name, its changes in diff order, and the content diff it belongs to — D-057). `GtPdfiContentDiff` answers `changeCategories`: one per category name, sorted
by change count descending, then by category name (the whole name, e.g. `text changed`) in code-point order.

| Object | View (priority) | What it shows |
|---|---|---|
| `GtPdfiContentDiff` | Change categories (25, `gtChangeCategoriesFor:`) | name and count of each category; items spawn the `GtPdfiChangeCategory` |
| `GtPdfiPageDiff` | Change categories (25) | `forward` to its content diff's Change categories (`gtChangeCategoriesFor:`) |
| `GtPdfiChangeCategory` | Changes (10) | its changes, with the shared operation-change list builder |
| | Side by side (5, D-057, D-058) | a fit diff picture (below) of both whole pages with the effect area of each change of the category in A and in B as one orange layer (label: the category, e.g. `text changed 26`), followed — when a change of the category is a changed text-showing operation (`hasChangedGlyphs`) — by a red layer `changed glyphs` of the changed-glyph areas (next row); nothing else (no moved blocks, no pixel cells). With the toggle row and the four actions |
| | Side by side (changed glyphs) (6, D-057, D-058) | the same fit scaling with a single orange layer of each change's changed-glyph area, but **no toggle row and no actions** (the picture alone): every operation change answers `changedGlyphAreaInA`/`InB` (its effect area); a changed text-showing operation overrides them with the union of the areas of its changed glyphs (the glyphs of Changed glyphs, §14.5), so `text changed` shows only the characters that changed |
| shared builder `GtPdfiViewSupport class>>operationChanges:on:title:priority:` | — | gains a `Category` column, so Operation changes, block changes' Operations and Changes all show it (empty for same operations) |
| `GtPdfiContentDiff` Side by side (10) and Side by side (operations) (11) | — | each differing operation is outlined on its **effect area** in A and in B (`effectAreaInA`, `effectAreaInB` on operation changes) instead of its own area. Since D-058 both are fit diff pictures; since D-060 Side by side has one layer of all operations and the pixel cells, and Side by side (operations) one layer per change category, the moved blocks and the pixel cells hidden (below) |
| `GtPdfiPixelDiff` Pixel cells (10, D-058) | — | a fit diff picture with the single magenta layer `pixel cells <n>` (the cell areas, the same in A and in B) |
| `GtPdfiDiffPicture` | Picture (1, D-058) | the picture of its presentation with the toggle row and the four actions |

The page diff's Side by side, Side by side (operations) and Pixel cells stay `forward` views of the content and pixel diff views; a
forward view shows the actions of the view it forwards to, so they get the toggles and the four actions without code of their own.

**Diff pictures (D-058).** The diff side-by-side views show **all differences at once**: both pages scaled together to fit the
available size, each kind of difference a layer that can be shown or hidden, and actions that open the other presentations.
- `GtPdfiOverlayLayer` (`label:color:areasInA:areasInB:`, shown; `label:color:areasInA:areasInB:shown:`; `hidden` answers the same
  layer hidden — D-060): one group of outlines drawn on both pages. The class answers a palette of
  seven colours (orange, green darker, purple, cyan darker, brown, yellow darker, pink) and `colorAt: anInteger`, which cycles through it.
  `toggleButtonFor: someElements` answers a button with a 12×12 swatch of the layer's colour as icon and the label as text; a click hides
  the elements of the layer (on both pages) when any is visible and shows them otherwise, and the swatch turns very light grey while
  they are hidden (the aptitude overrides a label colour, hence the swatch). A hidden layer starts with its elements hidden and a grey swatch.
- **Layers of a content diff** (D-060). Side by side (`picture`) is the overview with two layers: `operations <n>` in orange — every
  differing operation on its effect area and every moved block on its area, in A and in B; `n` counts the operations (the differing
  ones plus those of the moved blocks); no layer when nothing differs or moved — and the pixel diff's layer (`pixel cells <n>` in
  magenta; `GtPdfiNoPixelDiff` answers no layer). Side by side (operations) (`operationsPicture`) splits the operations: one layer per
  change category in `changeCategories` order, the n-th coloured `colorAt: n`, labelled with the category (e.g. `text moved 1`), its
  areas the effect areas of its changes; then `moved blocks <n>` in blue on the moved block changes' areas in A and in B (no layer when
  no block moved); then the pixel diff's layer, **hidden** until its toggle is clicked.
- `GtPdfiDiffPicture` (abstract; `pageA:pageB:layers:`) answers `element`: on a white background the toggle row (a flow of one button
  per layer) above the picture of its presentation. Every build makes its own collections of layer elements, so a toggle hides only the
  outlines of its own picture; opened presentations start with every layer as it starts (shown, or hidden for a hidden layer), not as
  toggled in the picture they were opened from. `elementWithoutToggles` answers the picture alone,
  on white. Each page is drawn by `GtPdfiRendering>>layeredElementWith:collecting:within:` (the window of the
  presentation; the whole page except in the fit one) — the rendering's page canvas (raster or drawn page, as in the
  Rendered view, §10) with one full-size group element per layer holding the outlines of its areas in its colour; `GtPdfiNoRendering` answers its rendered element
  (no outlines).
- Four presentations, the subclasses: `GtPdfiFitDiffPicture` (both pages side by side, A left and B right, without titles — they would
  scale down with the pages — inside one `BlScalableElement` with `fitAll`: no scrolling; both pages are cropped to one window, everything
  drawn on either page and every layer area with a 10 pt margin, so that they use as much of the view as possible and stay aligned);
  `GtPdfiFullSizeDiffPicture` (the two scrollable full-size panes of `GtPdfiViewSupport sideBySide:title:and:title:`, the views before
  D-058); `GtPdfiPageADiffPicture` and `GtPdfiPageBDiffPicture` (one page at full size, scrollable, with its own side's areas).
  `asFit`, `asFullSize`, `asPageA`, `asPageB` answer the same pages and layers in another presentation.
- **Actions.** `withActions: aView` adds four label actions, `A`, `B`, `Full size` and `Fit`, each spawning that presentation
  (`[:aButton | aButton phlow spawnObject: self asPageA]`, …). The views build the picture in the stencil and add its actions:
  `(self picture withActions: aView explicit) title: 'Side by side'; priority: 10; stencil: [self picture element]`.
- Facts (layers in order): f11's `picture` has one layer, `operations 18` (18 areas per side); its `operationsPicture` the 15 category
  layers of f11 (`graphics state changed 2` orange, `structure inserted 2` green darker, `text style changed 2` purple, …,
  `text style inserted 1` pink, `transform changed 1` orange again — the palette repeats after seven); neither has a moved-block or pixel
  layer (fixture dumps have no raster). f7: `picture` `operations 5` (the five operations of the moved block, one area per side),
  `operationsPicture` `moved blocks 1` (blue). f8 (fixture dumps): `picture` `operations 1`, `operationsPicture` `colour changed 1`; f8's
  pixel diff at raster scale 1 (`GtPdfiDiffExamples>>f8PixelDiff`): `pixel cells 16` (magenta, 16 areas per side). f11's `text changed`
  category: `text changed 1` (orange) and `changed glyphs` (red).

**Cell diffs (D-061).** A differing cell of the pixel diff (§8.4.5) can be compared pixel by pixel.
- `GtPdfiPixelDiff>>cellDiffs` decodes both rasters once (depth 32) and answers one `GtPdfiCellDiff` per cell, in `cells` order:
  the pixel diff, the cell (`i @ j`), its extent in raster pixels (16 × 16, smaller at the right and bottom edges of the raster) and the
  pixel words of the cell in A and in B, row by row. `area` is the cell's device area (`GtPdfiPixelDiff>>areaOfCell:`, the formula of
  `cellAreas`). `GtPdfiPixelComparison` (point in raster pixels, word in A, word in B) compares one pixel: `isSame` (R, G and B, as
  §8.4.5), `deltas` (B − A for red, green, blue), `largestDelta`, `hexA`/`hexB` (`#RRGGBB`) and a one-line `description`.
- Views of `GtPdfiPixelDiff`: Cells side by side (15) — one row per cell diff: i, j, thumbnails of the cell in A, in B and of the
  difference (3 screen pixels per raster pixel, magnified without smoothing), the number of differing pixels and the largest difference;
  a row spawns the cell diff. Cells (20) stays.
- Views of `GtPdfiCellDiff`: Side by side (1) — A, B and the difference next to each other at 16 screen pixels per raster pixel (each
  raster pixel a sharp square), scaled together to fit the view (`BlScalableElement fitAll`), each in a light frame under its title; the
  differing pixels are outlined in magenta in A and B; in the difference, equal pixels are light grey and differing ones magenta,
  stronger the more they differ; a readout over the bottom right corner describes the pixel under the pointer (position, both values,
  B − A) and a click on a pixel spawns its `GtPdfiPixelComparison`. Pixels (2) — the differing pixels: x and y in raster pixels, a swatch
  and the hex value in A and in B, B − A per channel. Context (3) — the page around the cell in A and in B (the Rendered zoom of the
  cell's area, the cell outlined), scaled together to fit the view.
- View of `GtPdfiPixelComparison` (D-062): Side by side (1) — the pixel's position in raster pixels above three 120 × 120 swatches: A
  and B, each with its hex value and its red, green and blue values, and `B - A` in the colour the difference map gives the pixel, with
  B − A per channel (or `the same`) and the largest difference. A representative built from the f8 facts (pixel (10, 140), `#0000FF` →
  `#FF0000`) joins the diff representatives, so it does not need mutool.
- Facts: f8's pixel diff at raster scale 1 has 2 500 differing pixels in its 16 cells (the 50 × 50 rectangle); its first cell diff is
  cell (0, 8), 16 × 16, 24 differing pixels, the first at (10, 140), every one `#0000FF` → `#FF0000`, largest difference 255.

### 14.7 Examples (phase 5)
Class `GtPdfiOperationTypeExamples`; documents of f11 as every fixture document (§11.2, `GtPdfiDumpBackend` on the fixture dump). Each
example answers what it checks; assert the facts of `fixtures/EXPECTED-FACTS.md` ("Phase-5 facts on f11" and "Phase-5 facts on the
other fixtures") exactly:
- the operation classes of f2, f11 a (every operation) and the f5, f10 operations listed;
- the effect operations of f2, f11 a and f11 b (every operation listed there);
- the shown characters of f2's `Tj` (operation index 10) and of f11 a's operation index 13 (`<48656c6c6f> Tj`) — operation indexes are
  0-based, as everywhere in `EXPECTED-FACTS.md`;
- the f11 content diff facts (changed, deleted, inserted operations as listed) and the class of every changed operation;
- the text difference, movement, colour difference (f11 and f8), font difference and operand differences (`cm`, `re`, `Tc`) of f11;
- the Move map scales of f11's changed `Td` (overview, after one zoom in and after back to the start; close-up);
- the effect areas of f11's changed `Td` and `rg` (equal to the areas of the operations named there);
- the change categories of f11, f8 and f7 (none);
- f8's first cell diff (`GtPdfiDiffExamples>>f8CellDiff`, D-061; without mutool it answers the null pixel diff, as `f8PixelDiff`).

The f11 byte-scan, event and attribution facts are given for reference; phase 5 does not need scan, document or attribution examples for
f11 beyond what the content diff needs.

`GtPdfiCorpusExamples>>corpusPhase5`: the change-category facts of the corpus pairs (the pairs of `pairFacts` that have the fact
`page 1 change categories`, §11.2), as a corpus check like `corpusPhase4` (one fact per pair, key `page 1 change categories`; value: the category names in code-point order, each
followed by a space and its count, joined by `, ` — the format of `GtPdfiCorpusCheck class>>countsString:` (D-038), e.g.
`text changed 1, text moved 1`). All four corpus pairs (`p1`–`p4`) have change-category facts; those of `p2` and `p3` are empty.

`GtPdfiViewsExamples`: both f11 documents join rule 1 of §11.3; every new class with views gets a representative (the coverage guard
enforces it), e.g. one f11 operation of each type, the four typed changes and a generic changed operation of f11, f11's deleted `d` and
inserted `g`, a `GtPdfiShownCharacter`, a `GtPdfiChangeCategory`, a `GtPdfiDiffPicture` (f11's `picture asPageA`, D-058), a `GtPdfiCellDiff`
(`f8CellDiff`, among the diff representatives, D-061),
`GtPdfiNoFormInvocation` (f11's image `Do`), and `GtPdfiNoBlock new` and
`GtPdfiNoGlyph new` as null-object representatives (no fixture has an `MP` or an unbalanced closer).

### 14.8 Order of work
Follow the milestones of §0.6 (5.1 … 5.7). Run the existing examples after 5.1: introducing the types must not change any fact of phases
1–4. Log in `DECISIONS.md` every place where you read a rule of this section in a way another reader might not.

---

## 15. Documentation database (phase 6)

**Why.** This specification is written for the implementing agent. People who want to understand GtPdfi (what it shows, how it works,
why it is built this way) need a short documentation that shows real objects. In GT that is a Lepiter database: pages of text with
live views of the objects that the examples build.

**Starting point.** Phases 1–5 are implemented, the GtPdfi packages are loaded in the image, and every example passes. Read
`PROGRESS.md` and `DECISIONS.md` first. Phase 6 writes pages, not model code: the only code it adds is the showcase example class of
§15.5. Besides this document, read `fixtures/EXPECTED-FACTS.md` and the repository's `showcases/README.md`. Together with the code,
they are the sources of the pages.

### 15.1 Rules
1. **Audience and tone.** The pages are for people, not for an agent. They are neutral and factual, in the present tense, and give no
   instructions to the reader beyond how to open things. No phases, milestones, decision numbers or rule-by-rule detail, and no fact
   file is named: the corpus check "compares with facts produced by reference scripts". The start page says once that the full
   specification is `spec/INSTRUCTIONS.md` in the repository.
2. **Only what the code and this specification support.** Every statement is true of the code in the image and consistent with this
   document, `fixtures/EXPECTED-FACTS.md` and `showcases/README.md`. No plans, no comparisons with other tools, no performance claims.
3. **Nothing project-internal or tied to one organisation.** No names of companies, customers or people, and no e-mail addresses. No
   machine paths such as drive letters or user folders: paths are relative to the repository, or `FileLocator` expressions. No image,
   package or class that plain GT and the three packages of §3 do not have. If additional instructions (§0.4) add a package, the pages
   do not mention it.
4. **Write, do not copy.**
   - No sequence of 12 or more consecutive words from `spec/` or `showcases/README.md`.
   - No copied code, JSON or tables: refer to examples, classes and methods instead (§15.4).
   - A number appears only where a live snippet next to it shows it, as an inline example value, or where it describes the invented
     content of a fixture or showcase.
5. **Short.** The sizes of §15.3 are upper bounds. One idea per text snippet.
6. **Tools.**
   - Create pages and text snippets with the image's Lepiter MCP tools: `createLepiterPage`, `createLepiterSnippets` (with
     `parentSnippetUid` for nesting), `editLepiterSnippet` and `getLepiterPageContents`. Remove what turns out wrong with
     `removeLepiterSnippets` and `removeLepiterPage`.
   - `createLepiterPage` and `getLepiterPageContents` take a `databaseId`: the database's `uuidString`. The snippet tools find the page
     by its uid in the registered databases, so they work only after the registration of §15.2.
   - In this phase, `smalltalkCodeEvaluation` may:
     - create and register the database (§15.2), and set its name and table of contents;
     - create pages;
     - add example snippets with their properties, which the MCP tool cannot set (§15.4);
     - run the checks of §15.7.
   - Never write, rename or delete files of the database with file tools. Never change another database, and never set a user e-mail.

### 15.2 The database
- Folder `lepiter-gt4pdf/` at the root of the gt4pdf repository (next to `spec/`), database name `gt4pdf`. It is a
  new database with its own uuid: never copy files from another Lepiter folder (other Lepiter folders of the repository are unrelated).
- Create it through the Lepiter store, which writes `lepiter.properties` (schema and a new uuid) and `attachments/` itself. Name it at
  once: without a name, Lepiter derives one from the path. Then register it with the logical database and reload. The repository is
  found through Iceberg, as GT projects do:

```pharo
| folder created logical database |
folder := (IceRepository registry detect: [:each | each name = 'gt4pdf']) repositoryDirectory / 'lepiter-gt4pdf'.
created := LeLocalStoreLoad current loadAndMonitorFrom: folder.
created databaseName: 'gt4pdf'.
created monitor stopMonitoring.
logical := LeDatabasesRegistry defaultLogicalDatabase.
logical properties addRegisteredDirectory: folder.
logical reload.
database := logical databaseNamed: 'gt4pdf'.
database monitor saveDelay: Duration zero.
database uuidString
```

  Run it once. If the folder already exists:
  - its `lepiter.properties` names the database `gt4pdf`: an earlier session created it. Run the same expression without the
    three lines that use `created`; Lepiter ignores a directory that is already registered;
  - otherwise, stop and ask (§0.3).
- `repositoryDirectory` answers a `FileLocator`. Keep the expression exactly as it is, and always register the folder with it. Another
  form of the same folder, such as its `asFileReference`, is another URL and registers the database twice.
- The comment of `addRegisteredDirectory:` calls it deprecated. It is what GT projects use; do not look for a replacement.
- `saveDelay: Duration zero` makes this session write every change at once, instead of after 30 seconds. Run that line again after
  every `reload`.
- Pages: `createLepiterPage`, or `database pageBuilder title: aString; add`. Titles are unique in a database. Once the start page
  exists, run `database tableOfContentsPageID: startPage uid`.
- Lepiter writes `<page uid>.bak` whenever it rewrites a page file. The repository's `.gitignore` excludes them; leave them.
- In some images, `LeDatabasesRegistry defaultLogicalDatabase properties localFile` is `nil`, and then the registration lives only in
  memory. That is enough for this phase: check 2 of §15.7 shows that the files alone make the database.

### 15.3 Pages
The page tree, with exactly these titles:

- **gt4pdf**: the start page and table of contents
  - What gt4pdf shows
  - Getting started with gt4pdf
  - gt4pdf architecture
    - The file as written: byte scan
    - The backend: dumps and mutool
    - Document structure
    - Content streams and operators
    - Rendering and attribution
    - Areas and point queries
    - Findings
    - Comparing two PDFs
      - Object diff
      - Content diff
      - Pixel diff
    - Operation types and change categories
  - Exploring with the views
  - Examples, fixtures and corpus
  - Design decisions
  - Showcases: its children are Showcases at a glance, then the 16 showcase pages (§15.5)

**Start page.** Two sentences (what the tool is, and where the specification is), then one text snippet per link (`[[Page title]]`),
nested as in the tree. Showcases at a glance and the showcase pages are nested under Showcases, in this order.

**Reading order.** Each page under gt4pdf architecture ends with a link to the next page in the tree's order. Operation types
and change categories, the last one, links back to gt4pdf architecture. Each of these pages also links to its showcase in the
table of §15.5, where it has one.

**Sizes.** Sizes are words of text. Neither live snippets nor snippets that hold only a link are counted.

**Live content.** The column suggests the objects and the views (their titles in §10 and §14) that suit each page. Use the examples
that answer them.

| Page | Content | Words | Live content (suggestion) |
|---|---|---|---|
| gt4pdf | what the tool is; where the specification is; the links | ≤ 80 | none |
| What gt4pdf shows | the four layers of a PDF in brief; what one can see for one PDF and for two | ≤ 350 | f2's document, Summary or Anatomy, expanded; f8's content diff, Side by side, expanded |
| Getting started with gt4pdf | see below | ≤ 300 | one Pharo snippet, see below |
| gt4pdf architecture | the file as written (the byte scan) and the file as the backend sees it (the dump), joined by `GtPdfiDocument`; what is derived; the diff on top; the three packages; the links to the pages below it | ≤ 450 | f2's document, Objects |
| The file as written: byte scan | the sequential scan and its segments, revisions, xref tables and streams, object streams; why the scan never fails | ≤ 400 | f3's scan, Revisions; f6's scan, its xref |
| The backend: dumps and mutool | why there is a backend; the dump as a strict contract; the runner and its per-page fallback; the three backends | ≤ 400 | f2's dump, its pages; one rejected dump of §4.2 |
| Document structure | the effective object table; pages and inherited attributes; resources, fonts, XObjects, annotations and appearances | ≤ 400 | f5's document, Pages or Object tree; f5's annotation, its appearance |
| Content streams and operators | operations with byte ranges; operator families; blocks and form invocations; codespace; graphics state; the cross-check | ≤ 450 | f2's page content, Operations and Structure; the graphics state before a fill |
| Rendering and attribution | expected and actual units, their alignment, owners; unattributed and unrendered units; synthesized appearances | ≤ 400 | f2's rendering, Matched pairs |
| Areas and point queries | areas of units and owners; what is at a point, topmost first; the Rendered view | ≤ 300 | a point query on f2's text, its owners |
| Findings | what becomes a finding; severity, subject and byte range; where findings are shown | ≤ 250 | f4's document, Findings |
| Comparing two PDFs | the object diff, and per page a content diff and a pixel diff; noise rules; links to the three pages below it | ≤ 350 | f8's document diff, Summary and Pages |
| Object diff | walking both documents from the trailer by path; what is not compared; noise | ≤ 300 | the object diff of f2 and f3, its differences |
| Content diff | operation keys, top-level blocks; moved, changed, deleted and inserted; pairing by operator | ≤ 300 | f7's content diff, its block changes |
| Pixel diff | rasters, cells, comparing one cell pixel by pixel | ≤ 300 | f8's pixel diff, its cells (collapsed: it needs mutool) |
| Operation types and change categories | operation types; effect operations and effect areas; typed changes; categories; the layered pictures | ≤ 450 | f11's content diff, Change categories; the Move map of f11's changed `Td` |
| Exploring with the views | every object is inspectable; Source views highlight byte ranges; forwarded views; null objects say what is absent; a route from a document to one glyph | ≤ 350 | f2's document, Pages |
| Examples, fixtures and corpus | examples as checks and as documentation; one line per fixture; the corpus check; running the examples | ≤ 350 | none: annotations only |
| Design decisions | 8–10 decisions, two sentences each with the reason, e.g. own parser and interpreter, the backend only extracts, a strict dump contract, two layers kept apart and joined, a scan that never fails, variants and absences as classes, examples instead of tests, a deterministic diff, noise as explicit rules | ≤ 450 | none |
| Showcases | what the pairs are (invented, realistic, not tests); content changes and technical changes; one nested link per pair, in two groups: content changes (01–09) and technical changes (10–16) | ≤ 300 | none |
| Showcases at a glance | one sentence on what the page shows; then, under the headings Content changes and Technical changes, one text snippet per pair: its link in bold and one sentence on what changed, with its most telling view nested under it | ≤ 450 | one expanded example snippet per pair (§15.5) |
| Showcase NN: Title (16 pages) | §15.5 | ≤ 220 each | §15.5 |

**Getting started with gt4pdf** has four parts:
- **loading**: one sentence that points to the repository's `README.md`, without repeating it;
- **mutool**: what it adds and what works without it; how it is found (`GtPdfiMutoolLocation executable`); and where it is expected: on Windows
  where GT distributions ship it (`FileLocator imageDirectory / 'libraries-extra' / 'mutool-1.24.2'`), elsewhere as `mutool` on the
  `PATH`. Do not show the found executable in a live
  snippet: it is a machine path;
- **the entry points of §3**, as inline `code` in the text;
- **one Pharo snippet** that opens a showcase PDF with `GtPdfiNoBackend new`
  (`GtPdfiFixtures specDirectory parent / 'showcases' / '04-typo-fix-a.pdf'`).

### 15.4 Snippets
- **Live objects are example snippets** on existing examples that answer a GtPdfi object. Each one is nested under the text snippet
  that introduces it, and has:
  - `noCode: true`, so the page shows the view and not the example's code;
  - `previewShowSelector:` naming one `<gtView>` method of the object that the example answers;
  - `previewHeight:` between 250 and 450, so that the view fits.

  At most two snippets per page are `previewExpanded: true`. Expanded snippets use only examples that do not build a
  `GtPdfiMutoolBackend`. The exceptions: a showcase page, whose first snippet is expanded, and Showcases at a glance, whose 16
  snippets are all expanded (the page says that opening it builds every pair). `createLepiterSnippets` creates an example
  snippet without these properties, so add example snippets with an evaluation instead:

```pharo
aParentSnippet := (aPage allChildrenSnippetsMatching: [:each | each uid uidString = aSnippetUidString]) anyOne.
aParentSnippet addSnippet: (LeExampleSnippet new
    exampleBehaviorName: 'GtPdfiDiffExamples';
    exampleSelector: #f7ContentDiff;
    noCode: true;
    previewShowSelector: #gtBlockChangesFor:;
    previewHeight: 300;
    previewExpanded: true;
    yourself)
```

  `aSnippetUidString` is the `snippetUid` that `createLepiterSnippets` answered. The class and selectors here are illustrations: use the
  examples and views of your implementation.
- **Mutool examples.** An example that builds a `GtPdfiMutoolBackend` answers an object of another class when mutool is missing: e.g. a
  pixel diff answers the null pixel diff.
  - Its preview selector must be a view of both answers. Otherwise the snippet stays collapsed, and the text says what is seen without
    mutool.
  - To see the answers without mutool, build the same objects in a read-only evaluation, with
    `GtPdfiMutoolBackend executable: aFileReference rasterScale: 1` on a file that does not exist.
- **Slow examples.** Never preview the corpus examples or the views examples, since they take seconds to minutes. Name them with a
  `{{gtClass:…}}` or `{{gtMethod:…}}` annotation instead.
- **In text**, use annotations instead of copies:
  - `{{gtClass:GtPdfiDocument}}` for a class;
  - `{{gtMethod:GtPdfiPageDiff>>#gtChangeCategoriesFor:|label=#selector}}` for a view or method;
  - `{{gtExample:Class>>#selector|label=#aUnarySelector}}` for a value of an example's result. This runs the example when the page
    renders, so use it only on examples that do not build a `GtPdfiMutoolBackend`, and never on corpus or views examples.

  `[[Page title]]` links only to pages of this database. Lepiter renders headings (`#`, `##`), `**bold**`, `` `code` `` and `- ` lists
  inside a snippet. It does not render tables: put tabular content as nested snippets, one per row.
- **Pharo snippets** only where no example answers the object to show, or as the last snippet of a showcase page (§15.5). They have
  no side effects: they build and answer an object, write no files and register nothing. At most three lines, except on showcase pages.
- No pictures and no attachments: the views are the pictures.

### 15.5 Showcases
Each pair of `showcases/` has one page. It is titled `Showcase NN: Title` after the pair's heading in `showcases/README.md`, without
Markdown: e.g. `Showcase 02: Typographic apostrophe`, `Showcase 11: Kerning: Tj → TJ`. Write it in the page's own words (§15.1 rule 4),
in this order:
1. **What changed**: 2–4 sentences.
2. **Why it happens in practice**: one sentence. For 01–09, from the README's "Why it is realistic". For 10–16, the cause that the
   README's "What changed" names (a different tool, a library upgrade, another writer); add no other reason.
3. **Look at**: 2–4 live views of the pair, chosen among those the README names for it. Each has a one-line caption that says what
   GtPdfi shows in it. The first is expanded and the others are collapsed.
4. One sentence on what is seen without mutool.
5. `Explained in [[Page]].`: one link to the page of this table. No links to the previous or the next showcase.
6. **Build it yourself**: a heading, then a Pharo snippet that builds the two documents and their diff, so that the reader can run it:
   `folder` from `GtPdfiFixtures specDirectory parent / 'showcases'`, `backend` as `GtPdfiMutoolBackend rasterScale: 1`, `documentA`
   and `documentB` with `GtPdfiDocument file:backend:` on the pair's `-a.pdf` and `-b.pdf`, and `GtPdfiDocumentDiff from: documentA to:
   documentB` as the answer.

The pages of the table:

| Showcase | Page | Showcase | Page |
|---|---|---|---|
| 01 | Operation types and change categories | 09 | Content diff |
| 02 | Operation types and change categories | 10 | The file as written: byte scan |
| 03 | Operation types and change categories | 11 | Content streams and operators |
| 04 | Pixel diff | 12 | Document structure |
| 05 | Operation types and change categories | 13 | Operation types and change categories |
| 06 | Comparing two PDFs | 14 | Object diff |
| 07 | Content diff | 15 | Operation types and change categories |
| 08 | Operation types and change categories | 16 | Comparing two PDFs |

The architecture pages link back to one showcase each:

| Page | Showcase |
|---|---|
| The file as written: byte scan | 10 |
| Document structure | 12 |
| Content streams and operators | 11 |
| Rendering and attribution | 01 |
| Areas and point queries | 09 |
| Comparing two PDFs | 06 |
| Object diff | 14 |
| Content diff | 07 |
| Pixel diff | 04 |
| Operation types and change categories | 02 |

The backend and Findings pages link to no showcase.

**The examples.** The live views come from a new class `GtPdfiShowcaseExamples` in `GtPdfi-Examples`. All its examples are
`<gtExample>` and `<noTest>`, and assert nothing, because the showcases are not tests.
- **One example per pair**, named after the file stem without its number, in camel case (`signatureReplaced`, `typoFix`,
  `fontSubset`). It answers `GtPdfiDocumentDiff from:to:` of the pair's two PDFs in
  `GtPdfiFixtures specDirectory parent / 'showcases'`, built with `GtPdfiMutoolBackend rasterScale: 1`.
- **Deeper objects.** Where a live view of the page is on a deeper object (page 1's page diff, a category, one changed operation, one
  document), add one example per object, named `<pair><Object>` (e.g. `typographicApostrophePageDiff`,
  `typographicApostropheTextMoved`, `signatureReplacedDocumentA`). Each one answers the object from the pair's example. Add only those
  that the page's live views need.
- **Reaching them without class checks.** Reach a category by its name (category names are data, §14.6), and a changed operation as
  the first change of its category; never by class (§1).
- **Showcases at a glance** embeds one view per pair, with `previewHeight: 400`. For the content changes (01–09) it is the Side by
  side of page 1's page diff (`<pair>PageDiff`, `gtSideBySideFor:`). For the technical changes it is the view where the difference is
  easiest to see: 10 the document diff's Objects, 11 the page diff's Side by side (operations), 12 the Changed glyphs of a changed text
  operation, 13 the Operand differences of a moved text operation, 14 the document diff's Noise rules, 15 the page diff's Operation
  changes, 16 the page diff's Side by side.
- **No caching.** The examples rebuild the pair; only the first snippet of a page is expanded, so opening the page builds it once.
- **Without mutool**, the examples still answer a diff, with backend findings and without a pixel diff.
- The class adds no view, so the coverage guard of §11.3 is not affected.

### 15.6 Registration after loading
A fresh image that loads the project through Metacello does not know the database until it is registered. Do not change the baseline,
the README, or anything else outside `lepiter-gt4pdf/` and the GtPdfi packages. The phase report gives the expression that
registers the database for a reader: the repository lookup and `addRegisteredDirectory:` of §15.2, followed by
`LeDatabasesRegistry defaultLogicalDatabase reload`. It adds what the expression needs: the repository is cloned by Metacello, so that
Iceberg knows it as `gt4pdf`.

### 15.7 Checks (milestone 6.6)
Run them as read-only evaluations after the last change, and report each result.
1. **Saved**: `database monitor hasChanges` is false. The folder holds `lepiter.properties` and one `.lepiter` file per page.
2. **Loads from the files alone**: `LeLocalStoreLoad current onlyLoadReadOnlyFrom: folder` answers a database with the same page count,
   the name `gt4pdf` and the table of contents set. This is what a fresh clone sees.
3. **Links**: every textual link has its page. This expression answers an empty collection:
   `database pages flatCollect: [:page | (page allOutgoingTextualLinks reject: [:link | link isExistingPage]) collect: [:link | page title -> link targetPageTitle]]`.

   Every page is also reached from the start page by following links: walk `allOutgoingTextualLinks` breadth-first and resolve each
   `targetPageTitle` with `database pageNamed:`.
4. **Code references**: `(LeMissingCodeReferencesModelVisitor new missingReferencesInPage: page) isNotEmpty` is false for every page,
   with a new visitor for each page. It checks that the classes, methods and examples named in annotations exist.
5. **Example snippets**: check each example snippet (`page allChildrenDepthFirst`):
   - `doesReferenceExist` is true and `noCode` is true;
   - the example runs without error and answers an instance of a GtPdfi class;
   - its preview selector is a `<gtView>` method of that class (for mutool examples, of both answers, unless the snippet stays collapsed, §15.4).
6. **Pharo snippets**: each evaluates without error and answers an object.
7. **Rendering**: each page renders in a `BlScripter`, as GT's own Lepiter examples render pages
   (`LePictureByScripterExamples>>scripterWithPage:`). Set `extent: 1000 @ 4000` on the scripter before `element:`, so that the page's
   snippets are laid out, then `pulse`.
   - There is no error.
   - The number of `LeExampleSnippetElement`s equals the number of example snippets of the page. If a page is taller, raise the
     height.

   Do not build the element in a plain `BlSpace` from an evaluation: the text editor then fails with `BrEditorWrongThreadError`.
8. **Not copied**: no sequence of 12 consecutive words of any text snippet occurs in `spec/INSTRUCTIONS.md`,
   `spec/fixtures/EXPECTED-FACTS.md` or `showcases/README.md`. Compare in lower case, splitting on whitespace and punctuation.
9. **Neutral**:
   - no text snippet contains an e-mail address, a drive letter or `pharo-local`, or names a company, customer or person;
   - every class named in an annotation or an example snippet is in the three packages of §3 or in plain GT;
   - `lepiter.properties` has no `userEmail`, and every e-mail field of the page files is `<unknown>` (read the files; do not change them).
10. **Examples**: every example of phases 1–5 still passes.
    - Run `examplesInClassesRun` on each fast example class separately.
    - Run the corpus examples and the views examples one by one with `exampleMethodRun`, because one call over them exceeds the
      tools' time limit.
    - Leave out `GtPdfiShowcaseExamples`.
    - Additional instructions (§0.4) say whether their example classes count.

### 15.8 Order of work
Follow milestones 6.1–6.7 of §0.6:
- In 6.2, create every page with its title only, and the start page, so that every link resolves when it is written.
- Then write the pages in the order of §15.3.

Log in `DECISIONS.md` every page you added, merged or left out compared with §15.3. Also log every place where the code made you
describe something differently from this document.
