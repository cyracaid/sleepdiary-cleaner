% Hand-maintained. Deliberately omits the roxygen2 header so that
% devtools::document() skips this file instead of regenerating it --
% man/ in this package uses grouped, hand-written .Rd files.
\name{figure_cleaning_effect}
\alias{figure_cleaning_effect}
\title{Figure 2 --- Effect of cleaning (before vs after)}
\usage{
figure_cleaning_effect()
}
\value{
The combined \code{ggplot} object, invisibly. Called for its side effect of
writing \file{figures/Figure_2_Cleaning_Effect.png}.
}
\description{
Three-panel figure showing what cleaning actually changed.
}
\details{
The three panels are:
\describe{
  \item{A}{Bedtime-to-try-sleep interval before versus after correction,
    drawn as a combined boxplot and violin. The interval is not SOL: the
    sleep item is the time the person tried to sleep, and SOL follows it
    (Carney et al., 2012).}
  \item{B}{TST distribution after cleaning, stacked by flag severity.}
  \item{C}{Individual record changes --- the interval before versus after
    correction, coloured by correction type (automatic, manual, unchanged).
    This panel is the one that shows only corrected observations moved.}
}

Takes no arguments. All data is extracted from \code{corrected_ema_data} in
the global environment, so the pipeline must have been run first ---
otherwise the function stops with an explanatory message.

Requires the \pkg{patchwork} package for the combined layout.
}
\seealso{
\code{\link{figure_pipeline_workflow}} for the companion flow diagram, and
\code{\link{run_pipeline}} to produce the required input.
}
\examples{
\dontrun{
# Needs a full pipeline run first (about 20 s), so checks do not run it.
proj <- file.path(tempdir(), "sleepcleanr_demo")
dir.create(proj)
run_synthetic_demo(project_dir = proj, verbose = FALSE)   # about 20 s
# the figure is also saved under figures/ in the working directory
owd <- setwd(proj)
figure_cleaning_effect()
setwd(owd)
}
}
