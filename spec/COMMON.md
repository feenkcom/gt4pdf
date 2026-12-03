<!-- Generated from the Lepiter database "gt4pdf Spec" (lepiter-spec/). Edit the pages there and export them with the page "Export the instructions". -->

# gt4pdf — common instructions for every implementing agent

The gt4pdf repository has two parts, each specified for implementing agents:
- **Part A, GtPdfi** (`spec/INSTRUCTIONS.md`): inspecting PDFs at the level of their file format, and diffing two PDFs.
- **Part B, GtPdfw** (`spec/WRITER.md`): writing PDFs so that every step can be seen and replayed, and exporting Lepiter pages and
  databases as PDF books.

This document holds what both parts share: how to work, the rules, and the conventions for views, examples and documentation. Read
it completely, then the document of your part. A part's document may add to these rules; it changes one only where it says so
explicitly. Section numbers here start with C (§C0 …), those of Part A with no letter (§0 …), those of Part B with W (§W0 …).

---

## C0. How to work

### C0.1 Phases
Each part is divided into phases, listed in its document. **Each phase is done by one agent, which stops and reports at the end of
its phase** (§C0.8); the orchestrator then starts the next one (§C0.7). A phase agent may also start in the middle of a phase,
continuing earlier work: then it reads the progress file and the decision log of its part (§C0.5, §C0.6) and the existing code first,
and picks up at the first milestone not yet reached.

### C0.2 What is fixed and what you decide
Each part's document lists what it fixes (formats, public classes, rules, facts, views, examples) and what it leaves to you. Record
the decisions you make in those areas, and your interpretations of unclear rules, in the decision log (§C0.5).

### C0.3 When to stop and ask
Stop and ask the user, instead of choosing yourself, when:
- a rule seems wrong, or contradicts another rule or a fact of your part's facts files or of the facts files of additional
  instructions (§C0.4);
- a format cannot express something you need;
- you would need a public class your part does not name, a new external dependency, or a change outside the packages of your part;
- the tools to run examples (§C4.2) are not available to you;
- a fact does not hold and you cannot find the cause in your own code within a reasonable effort.

Never "fix" a fact, a schema or a facts file to make your code pass.

**Unattended runs.** When the kickoff message says the user is away, you cannot ask. Then, instead of stopping: record the question as
a `question` entry in the decision log with the option you take and why, mark it under "Blocked / waiting" in the progress file, and
continue with the option that stays closest to the instructions — never changing the design, a format or a fact. If a question blocks
everything that remains, finish what you can and report. The user reviews those entries afterwards.

### C0.4 Files
Each part's document lists its files in `spec/`, which are normative where it says so. `COMMON.md`, `INSTRUCTIONS.md` and `WRITER.md` are
exported from the Lepiter database "gt4pdf Spec" (one page exports all three); the other files of `spec/` are kept as files. Do not
modify anything in `spec/` except what your part's document allows explicitly. Each part has its own **implementation folder**, named in its document unless the message that
hands you the instructions names another one; it holds that part's decision log and progress file. Write them with your file tools
(Write/Edit), not through the image.

**Additional instructions.** The message that hands you the instructions may name an additional instructions file for the image you
work in. Read it right after your part's document. It may add rules of the image, a package that extends your part, more facts and
more examples; it changes a rule only where it says so explicitly. Without such a file, the instructions are complete.

### C0.5 Decision log
Maintain `DECISIONS.md` in your part's implementation folder. It records the important decisions of the implementation so that the
user can refine the instructions for later runs. It is read by people and by the next agent, so keep entries short and factual.

**File rules**
- Create the file (and the folder) if it does not exist.
- Append only: never delete or rewrite earlier entries, also not those of earlier runs. If a decision replaces an earlier one, add a new
  entry that says `Supersedes D-007` (or `W-007`) and why.
- Each phase agent starts its work with a heading `# Run <date> — phase <N>`. Entry numbers continue across phases, agents and runs,
  with the prefix of the part: `D-001`, … in Part A, `W-001`, … in Part B.

**When**: write the entry when you make the decision, before or together with the code that depends on it — not only at the end of the
phase. Before the phase report, check that every decision of the phase is logged.

**What to log** (always):
1. **Interpretation** — a rule you found unclear, or that could reasonably be read another way, and how you read it.
2. **Choice** — a decision in an area left to you that shapes more than one method: a private helper class, a data representation,
   an algorithm, a performance trade-off, how a view is organised.
3. **Question** — every §C0.3 stop: your question, the user's answer, and what you did. (The log does not replace §C0.3: a deviation
   from the instructions still needs the user's answer first.)
4. **Discovery** — something about the environment that the instructions do not say or get wrong: an image API that behaves
   differently, a tool behaviour, a PDF case no rule covers, a fact that only held after unexpected work.
5. **Deviation** — anything the user allowed you to do differently from the instructions.

Do not log method names, routine refactorings, or decisions the instructions already make.

**Entry format** (Markdown, exactly these fields; omit a field only where marked optional):
```
## W-012 — Font codes assigned per (glyph, text) pair
- Phase: W3 · Date: 2026-12-10 · Kind: interpretation | choice | question | discovery | deviation
- Sections: §W7.4; EXPECTED-FACTS W3
- Context: what made a decision necessary (1–3 sentences).
- Decision: what you did.
- Alternatives: what else was possible and why you did not take it. (optional for discoveries)
- Evidence: the example, fact or Class>>method that shows it. (optional)
- Suggested change to the instructions: concrete wording to add or change, or "none".
```

### C0.6 Progress file
Maintain `PROGRESS.md` in your part's implementation folder: a brief status that the user can read at any time. Update it **after
every milestone** of your part's milestone table (and when you stop to ask, §C0.3).

**Format** (Markdown, keep the whole file short — a status, not a diary):
```
# <part prefix> progress

## Current status            ← replace this section on every update
- Updated: 2026-12-10 14:20 · Phase W3 · Last milestone: W3.3 Glyph runs and text commands
- Examples: GtPdfwFontExamples 14/14 passed; GtPdfwTextExamples not started
- Next: W3.4 Font resources, codes and subsets
- Blocked / waiting for the user: none (or the open question, with its decision-log number)

## Milestones                ← append one line per milestone reached, never edit earlier lines
- 2026-12-10 11:05 · W3.1 TrueType reading — 6 classes; GtPdfwFontExamples 9/9
```
If a milestone cannot be reached as described (e.g. examples still fail), record it as reached only when it is; otherwise put the
reason under "Blocked / waiting" in the current status.

### C0.7 Agents
The Claude instance that the user hands the instructions to is the **orchestrator**. It implements nothing itself: it runs the phases
of one part in order, each in one new subagent, the **phase agent**.
- **Before a phase**, the orchestrator reads the part's `PROGRESS.md`. It skips a phase whose phase-report milestone is recorded, and
  starts the agent of the first phase that is not complete; that agent continues where the earlier work stopped (§C0.1).
- **The prompt of a phase agent** says which part and phase to implement and gives: the paths of `COMMON.md`, of the part's document,
  of the `spec/` folder and of the implementation folder; the additional instructions file, if any (§C0.4); that the user approved the
  design (§C1, Approval) and whether the user is away (§C0.3); and the phase reports of the earlier phases (§C0.8), as their agents gave
  them. It tells the agent to read `COMMON.md` and its part's document completely before it starts. It does not repeat, summarise or
  change the rules.
- **A phase agent** implements its phase only. While it runs, it alone changes the image, the decision log and the progress file: the
  orchestrator never runs two phase agents at the same time. A phase agent may start subagents of its own for read-only work (exploring
  the image, reading reference scripts, checking a fact); they compile nothing, run no examples and write no files.
- **After a phase report**, the orchestrator checks it against `PROGRESS.md` and continues with the next phase without asking, unless the
  report has an open question that needs the user's answer (§C0.3), examples of this or an earlier phase fail (§C0.8 says which), the
  report lists a deviation from the instructions, or the phase-report milestone is not recorded. Then it stops and reports to the user:
  the phase report and what it is waiting for. In an unattended run the recorded `question` entries do not stop it; it lists them at
  the end.
- **A correction** to a phase that has reported is made by a new agent for that phase, with the problem in its prompt. The orchestrator
  sends no further messages to a phase agent that has finished.
- **The final message** of the orchestrator, after the last phase or when it stops: one line per phase (the milestones reached and the
  example counts), the open questions, and the decision-log entries that suggest a change to the instructions.

### C0.8 Phase report (when you stop)
List: classes created (public and private helpers), the result of running all examples of your part — for Part B also those of
Part A, which it uses as its oracle — (passed/failed, failing examples with reasons), any deviation from the instructions and why, and open questions. Then list the decision-log entries added in
this phase (number and title), and separately those with a suggested change to the instructions. Update `PROGRESS.md` with the
phase-report milestone before you send the report. Do not start the next phase: the orchestrator does (§C0.7). The report goes in your
final message, which is what the orchestrator receives; keep it to about 40 lines.

---

## C1. Rules for this work

These rules are complete for both parts: apply no other coding conventions, unless additional instructions (§C0.4) add them
explicitly. A part adds its own rules and intended exceptions in its §1 / §W1.

**Coding conventions**:
- no `instVarNamed:`, no `respondsTo:`, no `isKindOf:`/`class =` checks to choose behaviour — use polymorphism;
- variants are classes, not symbols or strings — except values that are PDF data (an operator token, a name, a font name, a marker name);
- no `perform:` with a stored selector and no stored block to choose behaviour (Pluggable Selector / Pluggable Block): use
  polymorphism. A part names the only boundaries where `perform:` is allowed;
- absent concepts are null objects, never `nil`;
- class-side factory methods with private `set…` initializers; eager initialization (no lazy initialization in accessors);
- temporaries in the innermost scope; `^cond ifTrue: [a] ifFalse: [b]` as one expression;
- **comments**: allowed only to state intent (why something is done, which PDF rule it implements, e.g.
  `"PDF 32000-1 §7.5.4: xref rows are 20 bytes"`). Never write comments that paraphrase what the code does. Keep them short and rare;
  every class has a class comment of one to three sentences saying what it is for;
- classes subclass `Object`, or the GT or Pharo class their role needs (`Error` for an error, a Bloc element for an element, a Sparta
  class for a canvas); an abstract class needs no special prefix, and a concrete class may have subclasses;
- files through `FileReference` and `FileLocator`; JSON through `STONJSON`; the `{}` brace array syntax is allowed;
- `printString`, `gtDisplayString` and `printOn:` may be used anywhere to display values (view labels, descriptions, messages); never
  parse their output, and never write them into a PDF;
- the packages of both parts use only classes and methods of plain GT and Pharo (and their own); nothing in them names or depends on a
  particular organisation, customer or person. Where an order of strings is a fact, compare by code point explicitly; do not rely on
  the default string comparison, which an image may change.

**Tools**: use the image's MCP tools directly (no HTTP); batch reads and compiles; never compile code through `smalltalkCodeEvaluation`.
Create classes with the image's class-creation tool, in the package of your part, with all their instance variables when you can: the
first instance-variable change of an existing class can be slow. `smalltalkCodeEvaluation` may be used for read-only diagnostics
(inspecting objects your code built, trying a snippet) — never to compile, and never to create or delete files outside
`FileLocator temp / '<part folder>'` (`gtpdfi`, `gtpdfw`) — except in documentation phases, where evaluations create, register and fill
the documentation database through the Lepiter API (§C5), and except what your part's document allows explicitly. The only files you
write outside the image and that temporary directory are your part's decision log, progress file and the files your part's document
allows.

**Agents**: start subagents only as §C0.7 says. Everything a phase agent needs is in the instructions, the spec files, the image and
the reports of the earlier phases. When §C0.3 says stop and ask, stop and ask, also where other guidance tells you to keep trying
without asking. The decision log, the progress file and the phase reports are the only records the agents write, and in a
documentation phase the documentation database.

**Approval**: the user approves the design in the message that hands you the instructions; that approval covers compiling code that
implements it, running the examples and, in a documentation phase, creating, registering and filling the documentation database. The
orchestrator passes this approval on to every phase agent. If the user's message does not give it, ask before compiling.

**Examples instead of tests**: both parts are verified with **GT examples** (`<gtExample>` methods), not SUnit tests (§C4).

---

## C2. PDF in brief

A PDF has four layers: (1) **file syntax** — header, numbered objects, cross-reference (xref) tables or streams, trailers,
`startxref`, `%%EOF`; incremental updates append new revisions; (2) **document structure** — catalog, page tree, pages with
resources, annotations, outlines, destinations; (3) **content streams** — a postfix operator language (`q`, `cm`, `re`, `f`, `BT`, `Tf`,
`Tj`, `Do`…) executed in order; (4) **fonts** — the bytes shown by `Tj` are codes; the font's encoding or CMap splits them into
glyphs, and its `/ToUnicode` gives their text. Part A reads all four; Part B writes all four, and uses Part A to check what it wrote.

MuPDF's `mutool` is found as Part A §4.4 says: in the image's `libraries-extra` folder where GT distributions ship it (Windows), and
otherwise as `mutool` on the `PATH`. Both parts use it only as an optional backend or check: everything works without it, and examples
that need it assert nothing about its results when it is missing.

---

## C3. Views

Every model object must be inspectable in detail. Rules for all views:
- list items open (spawn) the model object they show;
- views never fail on null objects: they show an empty or explanatory view instead;
- **when an object should show a view of another object, use a `forward` view**. This is the only allowed way: never duplicate the
  other object's view code, and never call the other object's view method directly (e.g. `^(range gtSourceFor: aView) priority: 20` is
  not allowed) — a direct call loses the information that one view was created from another object's view. `forward` views are filled
  asynchronously and cost about 1 s each in the view tester; that is acceptable because views are tested selectively (§C4.3);
- every view declares the question it answers with `question:` (`GtPhlowView>>question:`): one short, concrete question about the
  inspected object, e.g. `question: 'Which objects does this PDF contain?'`; agents read it to know what the view is for. A `forward`
  view states the question its target view answers for this object. `question:` answers the question, not the view: in a cascade,
  send it right after `title:`, and a view built by a helper is `^(… ) question: '…'; yourself`;
- each part's document lists the views every class must have; add more only if useful.

---

## C4. Examples

### C4.1 Classes and style
- Examples are in the examples package of their part; example classes (those with `<gtExample>` methods) subclass `Object`, helper
  classes of the examples package what their role needs; examples are instance methods with the `<gtExample>` pragma, in protocol
  `examples`.
- Every example **answers the object it built**, so it can be used in documentation and opened in the inspector. Assert facts with
  `self assert:` and `self assert: actual equals: expected`; compare floating-point values with a tolerance of 0.001.
- Build examples on each other: an example that needs an object another example builds calls that example.
- Name examples after what they show (e.g. `f2Document`, `helloWorldScript`, `shapesPageRecords`).
- An example that needs mutool asserts nothing about mutool's results when the mutool executable does not exist, and says so in what
  it answers.

### C4.2 Running them
Run examples **whenever you want, as often as you want** — while developing, not only at the end — with the MCP tools
`exampleMethodRun` (one example) and `examplesInClassesRun` (all examples of the given classes), or as the additional instructions
(§C0.4) say for the image you work in. Every MCP call must finish well under 40 s: split slow example classes and run slow examples one by one.

### C4.3 View examples are selective
Every view must be created as the part's document says, and **every `<gtView>` method must be exercised**, but not on every object.
`assertObjectPhlowViewsFor:` costs a noticeable time per object, so choose few:
1. the main objects of the part on every fixture or case the part names for them;
2. **one representative per class** that defines a `<gtView>` method, with real content; a second one only where a view behaves
   differently;
3. **null objects**: for each class whose views can meet a null object, one instance in that state;
4. a **coverage guard** per part (`viewClassesCovered`): it collects the part's classes that define `<gtView>` methods and asserts that
   each is represented in 2.; it answers the list of classes with the object used for each.

Group the checked objects into examples that each run well under 40 s (about 12 objects per example).

---

## C5. Documentation database

Each part documents itself, in its documentation phase, in the Lepiter database `gt4pdf` (folder `lepiter-gt4pdf/` at the root of the
repository). Part A's documentation phase creates it (§C5.2); a later part adds pages to it. A part's document gives its page tree, page
sizes and live content, and may change a rule of this section explicitly.

### C5.1 Rules
1. **Audience and tone.** The pages are for people, not for an agent. They are neutral and factual, in the present tense, and give no
   instructions to the reader beyond how to open things. No phases, milestones, decision numbers or rule-by-rule detail, and no fact
   file is named. The start page says once that the full specification is in `spec/` in the repository.
2. **Only what the code and the instructions support.** Every statement is true of the code in the image and consistent with the
   instructions and their facts files. No plans, no comparisons with other tools, no performance claims.
3. **Nothing project-internal or tied to one organisation.** No names of companies, customers or people, and no e-mail addresses. No
   machine paths such as drive letters or user folders: paths are relative to the repository, or `FileLocator` expressions. No image,
   package or class that plain GT and the packages of the parts do not have. If additional instructions (§C0.4) add a package, the pages
   do not mention it.
4. **Write, do not copy.** No sequence of 12 or more consecutive words from `spec/` or `showcases/README.md`. No copied code, JSON or
   tables: refer to examples, classes and methods instead (§C5.3). A number appears only where a live snippet next to it shows it, as an
   inline example value, or where it describes the invented content of a fixture or showcase.
5. **Short.** The sizes a part gives are upper bounds. One idea per text snippet.
6. **Tools.**
   - Create pages and text snippets with the image's Lepiter MCP tools: `createLepiterPage`, `createLepiterSnippets` (with
     `parentSnippetUid` for nesting), `editLepiterSnippets` and `getLepiterPageContents`. Remove what turns out wrong with
     `removeLepiterSnippets` and `removeLepiterPage`.
   - `createLepiterPage` and `getLepiterPageContents` take a `databaseId`: the database's `uuidString`. The snippet tools find the page by
     its uid in the registered databases, so they work only after the registration of §C5.2.
   - In a documentation phase, `smalltalkCodeEvaluation` may: create and register the database (§C5.2) and set its name and table of
     contents; create pages; add example snippets with their properties, which the MCP tool cannot set (§C5.3); run the checks of §C5.4.
   - Never write, rename or delete files of the database with file tools. Never change another database, and never set a user e-mail.

### C5.2 The database
- Folder `lepiter-gt4pdf/` at the root of the gt4pdf repository (next to `spec/`), database name `gt4pdf`, its own uuid: never copy files
  from another Lepiter folder (other Lepiter folders of the repository are unrelated).
- Part A's documentation phase creates it through the Lepiter store, which writes `lepiter.properties` (schema and a new uuid) and
  `attachments/` itself, names it at once (without a name Lepiter derives one from the path), and registers it with the logical database.
  The repository is found through Iceberg, as GT projects do:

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

- When the folder already exists and its `lepiter.properties` names the database `gt4pdf`, run the same expression without the three
  lines that use `created` (Lepiter ignores a directory that is already registered); when it names another database, stop and ask (§C0.3).
- `repositoryDirectory` answers a `FileLocator`. Keep the expression exactly as it is, and always register the folder with it: another form
  of the same folder, such as its `asFileReference`, is another URL and registers the database twice.
- The comment of `addRegisteredDirectory:` calls it deprecated. It is what GT projects use; do not look for a replacement.
- `saveDelay: Duration zero` makes the session write every change at once instead of after 30 seconds. Run that line again after every
  `reload`.
- Pages: `createLepiterPage`, or `database pageBuilder title: aString; add`. Titles are unique in a database. The start page is the table
  of contents (`database tableOfContentsPageID: startPage uid`).
- Lepiter writes `<page uid>.bak` whenever it rewrites a page file; the repository's `.gitignore` excludes them; leave them.
- In some images `LeDatabasesRegistry defaultLogicalDatabase properties localFile` is `nil`, and then the registration lives only in
  memory. That is enough: check 2 of §C5.4 shows that the files alone make the database.
- **Registration after loading.** A fresh image that loads the project through Metacello does not know the databases until they are
  registered: `BaselineOfGt4PDF loadLepiter` registers `lepiter-spec` and `lepiter-gt4pdf` (the README says so). It finds the repository
  through Iceberg, so the repository must be known to Iceberg (a `github://` load, or the clone added to Iceberg, §C6). Do not change the
  baseline, the README or anything else outside the database folder and the part's packages for it.

### C5.3 Snippets
- **Live objects are example snippets** on existing examples that answer an object of the part. Each is nested under the text snippet
  that introduces it and has `noCode: true`, `previewShowSelector:` naming one `<gtView>` method of the object the example answers, and
  `previewHeight:` between 250 and 450. At most two snippets per page are `previewExpanded: true`, and expanded snippets use only
  examples that do not run mutool. `createLepiterSnippets` creates an example snippet without these properties, so add example snippets
  with an evaluation:

```pharo
aParentSnippet := (aPage allChildrenSnippetsMatching: [:each | each uid uidString = aSnippetUidString]) anyOne.
aParentSnippet addSnippet: (LeExampleSnippet new
    exampleBehaviorName: 'AnExamplesClass';
    exampleSelector: #anExample;
    noCode: true;
    previewShowSelector: #gtSomeViewFor:;
    previewHeight: 300;
    previewExpanded: true;
    yourself)
```

  `aSnippetUidString` is the `snippetUid` that `createLepiterSnippets` answered.
- **Mutool examples** (examples that run mutool) may answer an object of another class, or one in another state, when mutool is missing. Their preview selector must be a view
  of both answers; otherwise the snippet stays collapsed and the text says what is seen without mutool. To see the answers without mutool,
  build the same objects in a read-only evaluation with `GtPdfiMutoolBackend executable: aFileReference rasterScale: 1` on a file that does
  not exist.
- **Slow examples** (seconds or more: corpus checks, views examples, exports with figures) are never previewed. Name them with a
  `{{gtClass:…}}` or `{{gtMethod:…}}` annotation instead.
- **In text**, use annotations instead of copies: `{{gtClass:AClass}}`; `{{gtMethod:AClass>>#aSelector|label=#selector}}` for a view or
  method; `{{gtExample:AClass>>#anExample|label=#aUnarySelector}}` for a value of an example's result — this runs the example when the page
  renders, so use it only on fast examples that do not run mutool. `[[Page title]]` links only to pages of this database. Lepiter renders
  headings (`#`, `##`), `**bold**`, `` `code` `` and `- ` lists inside a snippet; it does not render tables: put tabular content as nested
  snippets, one per row.
- **Pharo snippets** only where no example answers the object to show. They have no side effects: they build and answer an object, write
  no files and register nothing; at most three lines.
- No pictures and no attachments: the views are the pictures.

### C5.4 Checks
Run them as read-only evaluations after the last change, and report each result.
1. **Saved**: `database monitor hasChanges` is false; the folder holds `lepiter.properties` and one `.lepiter` file per page.
2. **Loads from the files alone**: `LeLocalStoreLoad current onlyLoadReadOnlyFrom: folder` answers a database with the same page count, the
   name `gt4pdf` and the table of contents set.
3. **Links**: every textual link has its page (for every page, each link of `allOutgoingTextualLinks` answers true to `isExistingPage`) — and
   every page is reached from the start page by
   following links breadth-first (`allOutgoingTextualLinks`, `database pageNamed: link targetPageTitle`).
4. **Code references**: `(LeMissingCodeReferencesModelVisitor new missingReferencesInPage: page) isNotEmpty` is false for every page, with a
   new visitor per page.
5. **Example snippets**: each has `doesReferenceExist` and `noCode` true; its example runs without error and answers an instance of a class
   of the part; its preview selector is a `<gtView>` method of that class (for mutool examples, of both answers, unless the snippet stays
   collapsed).
6. **Pharo snippets**: each evaluates without error and answers an object.
7. **Rendering**: each page renders in a `BlScripter`, as GT's own Lepiter examples render pages (`LePictureByScripterExamples>>
   scripterWithPage:`): `extent: 1000 @ 4000` on the scripter before `element:`, then `pulse`. There is no error, and the number of
   `LeExampleSnippetElement`s equals the number of example snippets of the page (raise the height for taller pages). Do not build the
   element in a plain `BlSpace` from an evaluation: the text editor then fails with `BrEditorWrongThreadError`.
8. **Not copied**: no sequence of 12 consecutive words of any text snippet occurs in the Markdown files of `spec/` (recursively) or in
   `showcases/README.md`, compared in lower case, splitting on whitespace and punctuation.
9. **Neutral**: no text snippet contains an e-mail address, a drive letter or `pharo-local`, or names a company, customer or person; every
   class named in an annotation or an example snippet is in the packages of the parts or in plain GT; `lepiter.properties` has no
   `userEmail`, and every e-mail field of the page files is `<unknown>` (read the files; do not change them).
10. **Examples**: every example of the part (and of the parts it uses) still passes, leaving out `<noTest>` examples, each MCP call under
    40 s (§C4.2); the part's document may say more.

---

## C6. Validation in a plain image

A part says in its document when it is validated in a fresh plain Glamorous Toolkit image downloaded from the GT website, with nothing
else loaded (Part B: §W0.3; Part A was validated this way after its last phase). Copy the repository folder **including its `.git`
folder** (a copy, not a `git clone`: files saved but not committed must come along) to `pharo-local/iceberg/feenkcom/gt4pdf` next to the
image (where the fixtures are expected), make it known to Iceberg, and load it **from the files on disk**:

```pharo
| folder |
folder := FileLocator imageDirectory / 'pharo-local' / 'iceberg' / 'feenkcom' / 'gt4pdf'.
(IceRepositoryCreator new location: folder; createRepository) register.
Metacello new
	baseline: 'Gt4PDF';
	repository: 'tonel://' , (folder / 'src') fullName;
	load.
BaselineOfGt4PDF loadLepiter
```

(A `gitlocal://` load would read the committed versions, not the files on disk. Check these selectors in the plain image first and log
what you used; check before loading that `Smalltalk globals includesKey: #BaselineOfGt4PDF` is false.) Then run every example of the part and of the parts it uses,
once with mutool where GT ships it (`libraries-extra/mutool-<version>/`) and once without (rename the folder). Scripts for the headless command line (`GlamorousToolkit-cli`, `st script.st`) end with
`Smalltalk snapshot: false andQuit: true` and write their results to a file; never redirect the image's standard output (the image
hangs when stdout is not writable).
