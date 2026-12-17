<!-- Cover letter draft, 2026-12-16. Required in the submission zip. TODO items need facts that only the authors have. -->

Dear Editors,

We submit "sleepcleanr: A Reproducible Pipeline for Cleaning Sleep Diary Data" for consideration in The R Journal.

**What the article describes.** sleepcleanr is an R package that cleans self-reported sleep diaries collected by ecological momentary assessment. It reads raw clock times and free-text durations, repairs and orders the clock times with explicit rules, flags what it cannot repair with confidence for a person to review, applies the person's corrections in the next run, and records the source of every changed value. The article describes the design, walks through a complete run on a bundled diary with 32 injected mistakes, and reports the package's behavior on a synthetic benchmark of 5,110 injected errors, with its limits.

**Why it fits the Journal.** The article is about one R package and its use. The package is on CRAN (version TODO(version), accepted TODO(date)) and its source and issue tracker are on GitHub. The article is written in R Markdown with rjtools; the code that produces every table and figure is in the submission and uses only the data bundled with the package and the result files in the supplement, and the article renders in well under 10 minutes.

**What is new relative to existing packages.** General validation and cleaning packages such as validate, errorlocate, dcmodify and deducorrect work on columns that already hold comparable values, and the experience-sampling and sleep packages we read start from times that are already stored as times. We found no package that handles the step between typing and analysis for a sleep diary: reading the raw strings, repairing and ordering the clock times, flagging the rest for a person, applying the corrections and recording every change. The article says what we compared and how, and that the comparison is by function and not by performance.

**Evidence of use and maintenance.** The package has been used in one laboratory's study. TODO(author): state plainly whether anyone outside the author team has used it, cited it or opened issues, and list the release history and continuous integration (checks on three platforms) that exist. If there is no outside use yet, say so and say what is planned. The article states in its discussion that the shipped thresholds were set on one laboratory's data.

**Prior publication.** The article has not been published or submitted elsewhere. TODO(author): confirm this on the day of submission.

Sincerely,
TODO(author names)
