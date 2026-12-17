# What a published R Journal software article looks like (5 recent examples)

Read 2026-12-16 on the journal site. The five are all single-package articles from the 2026-2 and 2026-3 issues. None is about sleep or diary data; I picked them for format. The issue listing offered no data-cleaning article, so the closest topic matches are `blocking` (record linkage, a data-preparation step) and `exametrika` (test data analysis).

How the numbers were obtained: I opened each article page in the browser pane and counted headings, words, figures, tables, code blocks and references from the page itself. Abstract word counts for `rPAex` and `exametrika` (about 150 and 165) come from a subagent that read the text; the other abstract counts I measured. Page numbers are only known for `blocking` (pp. 161 to 174, from the page's citation block). In a second pass (same day) I read the abstract, the whole introduction, the related-software or background section, the opening of one core section, one application section and the closing section of each article from the page text. I did not read the middle of every article end to end; the "habits" at the bottom come from structure, not from judging the writing.

## The five articles

| Article | Authors' topic | Words on page (all included) | Abstract | Top-level sections |
|---|---|---|---|---|
| `blocking` (RJ-2026-029) | record linkage and deduplication | about 6,100 | 116 words | 1 Introduction (with 1.1 background, 1.2 existing software and our contribution, 1.3 outline); 2 Blocking of records using `blocking()` function; 3 Case studies; 4 Summary; 5 Acknowledgements |
| `exametrika` (RJ-2026-023) | test data engineering | about 8,700 | about 165 words | 1 Introduction; 2 Package overview; 3 Latent structure models; 4 Advanced network models; 5 Discussion; 6 Conclusion; 7 Acknowledgments |
| `rPAex` (RJ-2026-021) | experimental units in field images | about 7,500 | about 150 words | 1 Introduction; 2 Background; 3 Description of functions (one subsection per function); 4 Application in crop development; 5 Discussion; 6 Summary; 7 Acknowledgments |
| `highlightr` (RJ-2026-022) | highlighted text by source frequency | about 7,400 | not measured | 1 Introduction; 2 Related work; 3 Highlightr; 4 Practical applications of highlightr; 5 Conclusion; 6 Acknowledgements |
| `sugarglider` (RJ-2026-050) | glyph maps of spatiotemporal data | about 7,300 | 88 words | 1 Introduction; 2 Literature Review; 3 Software; 4 Application; 5 Conclusion (with acknowledgements inside it) |

| Article | Figures | Tables | Code blocks | References (with DOI) | Supplement |
|---|---|---|---|---|---|
| `blocking` | 2 | 2 | 35 | 44 (20) | zip |
| `exametrika` | 4 | 2 | 24 | 22 (5) | zip |
| `rPAex` | about 8 | several | 20 | 20 (16) | zip |
| `highlightr` | about 8 | 2 | 5 | 43 (5) | zip |
| `sugarglider` | about 8 | 4 | 16 | 12 (7) | listed |

Figure counts are approximate for the last three (the page has panel images and logos; I counted images wider than 150 px). Every article page links a PDF and a supplement zip. At 6,000 to 8,700 words with figures and code, the one length I can confirm is 14 pages for `blocking`.

## What they share (this is the format)

1. **Numbered sections, sentence-case headings.** "1 Introduction", "2 Package overview". Function names in headings are code-styled, for example "2 Blocking of records using `blocking()` function". Only `sugarglider` uses Title Case for one heading ("Literature Review").
2. **One-paragraph abstract of 90 to 165 words,** unlabelled, no citations, no results claims. It states the problem, what is missing, then names the package and what it does.
3. **Introduction ends with a roadmap** (`blocking` has it as its own subsection 1.3, "Outline of the article").
4. **Related software is its own subsection or a short section after the introduction,** headed "Existing software and our contribution", "Background", "Related work" or "Literature review". `blocking` uses a list grouped by method type, each package linked to CRAN, then a paragraph on what the package adds. I found no table of competitors and no timing benchmark against other packages in the three where I could check.
5. **The middle is "package description" then "application".** One block that walks through the functions (in `rPAex`, one subsection per function; in `exametrika`, a repeated Model / Algorithm / Example pattern), then one or two worked case studies on data that ships with the package or is cited.
6. **Code:** many short chunks, 5 to 35 per article, the usual one to a few lines each, with printed output after the chunk where it matters. Function names in running text carry parentheses and backticks.
7. **Figures:** caption "Figure N: ..." below the image, and alt text present in the HTML (for `sugarglider` the alt text repeats the full caption; in `rPAex` two images have the empty alt "A picture .", which is what not to do).
8. **Ending:** Discussion and/or Conclusion or Summary, then Acknowledgements. The Acknowledgements section ends with two machine-made subsections, "CRAN packages used" and "CRAN Task Views implied by cited packages" (written by rjtools), and a "Supplementary materials" subsection. `sugarglider` says the article was created with knitr and rjtools.
9. **References:** author-year in the text, bibliography at the end, DOIs where they exist (not on every entry; 5 to 20 per article).
10. **Availability is not a separate section.** The package is a CRAN link in the introduction or in the text; the data are bundled with the package; there is no `sessionInfo()` block in the ones I checked.

## What this means for our skeleton (`sleepcleanr-rj.Rmd`)

- Our headings should be numbered and in sentence case; they already are sentence case.
- "Related software" can move inside the Introduction as "1.2 Existing software and our contribution" with a package list grouped by purpose, as `blocking` does. It must still be written with real packages I have installed and tried (not done).
- "Availability and reproducibility" is not a section in any of the five. A sentence in the introduction plus the supplement zip does the job. Our `sessionInfo()` section is optional.
- Our "Validation" section has no counterpart in the samples; the closest is "Application", a worked example on bundled data. Our benchmark results (injected errors, recovery rates) would fit there, kept short.
- Add the two auto-generated Acknowledgements subsections and a "Supplementary materials" subsection if rjtools does not add them itself (not checked, because rjtools is not installed).
- Plan for about 6,000 to 8,000 words including code. That is the range of these five and sits under the 20-page limit.


## Close reading: what each article does, move by move

Paraphrased, not quoted. What I read per article: abstract, introduction, related-software/background, the start of one core section, one application section, conclusion.

### `blocking` (the best model for us: a data-preparation package, clear and plain)

- **Abstract (116 words):** field problem in one sentence, what researchers must do without identifiers, why the standard method fails (assumes error-free, complete data), then the package and its method in one sentence, then a one-sentence roadmap "package design, functionalities, two case studies".
- **1.1 Background:** opens with the field problem and then a concrete, quantified case (a national register with 1.2 million records, a tenth missing the identifier, about half missing the address; "over 700 billion comparisons" if everything were compared). The number is what makes the need felt, before any package is named.
- **1.2 Existing software and our contribution:** packages grouped by method (deterministic, phonetic, probabilistic); for each, the package, its authors and year, the function name and the argument that does the job, in one or two sentences. Then a turning paragraph: "in practice the situation is more complicated" (missing values, typos), which is the gap; then the package's approach, a one-paragraph explanation of the technique, and a workflow figure whose numbered steps are explained one by one.
- **1.3 Outline:** three sentences, one per section.
- **2.1 The main function:** a bulleted list of the arguments (name, dash, meaning, default), then the returned object's elements as a second bulleted list. Plain reference style, no code yet.
- **3.1 Case study:** says which packages to load, then describes the bundled dataset (what it represents, how it was generated, row count, columns), then proceeds step by step: a sentence of prose, then a short code chunk, then its printed output. Choices are explained where they happen (for example why one concatenated text column is built, and that the default seed is 2023).
- **Summary:** three paragraphs: what was shown and who benefits; an honest limitation (privacy-preserving linkage not supported) with the package feature that leaves a door open; two concrete future extensions.

### `exametrika` (long, theory-heavy; worth copying for repetition, not for tone)

- Abstract names every model family and what the paper will show; one paragraph.
- Introduction argues why the field needs this (stakes of testing, a critique of a dominant method), then lists related literature per model type (a literature review, not a package comparison). No competitor package is compared.
- 2.2 documents the single data entry function with its full signature and explains each argument in a paragraph; then the workflow figure.
- Each method section repeats Model, Algorithm, Example, so readers compare methods the same way.
- The conclusion is two short paragraphs of broad claims ("significant advancement", "surpasses traditional approaches"), which is the one thing to avoid: reviewers dislike unsupported superiority claims.

### `rPAex` (useful for the function-by-function layout; the polish is uneven)

- Introduction builds from the field activity to the specific need (identify experimental units in images), then names what exists and what is missing.
- Background states in three sentences what two named packages do not do (one designs experiments but ignores field geometry; one maps a design but not spectral data). Short, specific, cited.
- Section 3 has one subsection per exported function, each with a one-sentence purpose, the syntax, the maths where needed, and an example with code and output.
- Application section says where the data come from (a public repository), the file name, and then the code to reproduce.
- Discussion states a limit in plain words (results depend on image accuracy). It also says no R package does this; that is a strong claim and reads as one.
- Flaws to avoid: broken figure references in the text, empty image alt text, formulas rendered twice.

### `highlightr` (a small utility package, written around its origin)

- Abstract: the analysis problem first, then what the package computes, then the output.
- Introduction explains the study the package came out of, then argues it is useful more widely, and promises to show different problem types.
- "Related work" covers visualisation approaches (word clouds, bigram plots, version comparison visualisations) rather than packages, then states the difference in one sentence: the aim is not to summarise one document but to relate a source to its derivatives.
- Application section starts by naming the data and where they come from, then explains why a method choice was made (fuzzy matching, because wording will not match exactly).
- Conclusion lists further uses; it reads as a list of ideas, not results.

### `sugarglider` (best at visual presentation and tables)

- Abstract is the shortest (88 words) and says exactly what is added over the existing plot type.
- Introduction in four short paragraphs: the problem, the existing method and its limit, the package with its two core functions named, then its customisation options.
- Implementation choices are justified in one paragraph (why it extends the plotting system the way it does, and that it matches an existing package).
- The reference tables list each aesthetic or option, its default and its meaning: tables of "name, default, description".
- Each example figure has a caption that says what the picture shows and what a reader should see in it, not just what it is. Alt text repeats the caption.
- Conclusion: what was shown, then two honest limits (tidy-format input only; overlapping glyphs in crowded maps) and how each might be handled.

## What to copy for `sleepcleanr`

1. **Quantify the problem in the first subsection of the introduction,** as `blocking` does: how many diary entries, how many times typed in the wrong format, how many nights per participant, what a person would need to check by hand. Use numbers from the final pipeline run, not from v5.
2. **Group existing tools by what they do** (diary tools, general data-validation packages, manual spreadsheet work) with function names; then say plainly what is missing: diary-specific rules and a recorded review loop.
3. **Show the pipeline as one numbered workflow figure** and explain each step in a numbered list below it.
4. **Document the main function's arguments and return value as two bulleted lists** before the example.
5. **Worked example:** state where the bundled data come from, how they were generated and what the 32 injected mistakes are; then prose, code chunk, output, in that order. Say why each choice was made at the point it is made.
6. **Tables of rules and thresholds** in the `sugarglider` form (name, default, meaning). Our `THRESHOLDS.md` already has this table.
7. **Figure captions that say what to look for.**
8. **Summary:** what was shown; limitations stated plainly (the five injected AM/PM errors on the sleep time that the rules miss; thresholds set on one laboratory's data; the review step needs a person); future work. Do not claim the package surpasses other approaches.
9. **Keep to 6,000 to 8,000 words with code,** as the five do.
